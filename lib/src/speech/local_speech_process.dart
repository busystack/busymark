import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../ai/ai_http_transport.dart';
import '../ai/ai_models.dart';
import 'speech_http.dart';
import 'speech_pcm.dart';

Future<Process> startSpeechProcess(
  String executable,
  List<String> arguments,
  AiCancellationToken token, {
  required String engine,
}) async {
  token.throwIfCancelled();
  try {
    final process = await Process.start(executable, arguments);
    if (token.isCancelled) {
      await waitForSpeechProcess(process..kill(), cancellationToken: token);
      token.throwIfCancelled();
    }
    return process;
  } on ProcessException {
    throw AiException(
      AiFailureCode.invalidConfiguration,
      '$engine is unavailable. Install the official engine to use it.',
    );
  }
}

Future<int?> waitForSpeechProcess(
  Process process, {
  AiCancellationToken? cancellationToken,
}) async {
  Future<int?> exitOrCancellation() {
    final token = cancellationToken;
    if (token == null) return process.exitCode;
    if (token.isCancelled) return Future<int?>.value();
    return Future.any<int?>([
      process.exitCode,
      token.whenCancelled.then<int?>((_) => null),
    ]);
  }

  try {
    final status = await exitOrCancellation().timeout(
      const Duration(seconds: 2),
    );
    if (status != null) return status;
  } on TimeoutException {
    process.kill(ProcessSignal.sigkill);
  }
  process.kill(ProcessSignal.sigkill);
  if (cancellationToken?.isCancelled ?? false) {
    // Cancellation must not hold a widget-test fake timer while the OS reaps
    // a process that has already received SIGKILL.
    unawaited(process.exitCode.catchError((Object _) => -1));
    return null;
  }
  return exitOrCancellation().timeout(const Duration(seconds: 2));
}

Future<Uint8List> runSpeechProcess(
  String executable,
  List<String> args,
  String text,
  AiCancellationToken token, {
  int limit = speechChunkMaxBytes,
}) async {
  final process = await startSpeechProcess(
    executable,
    args,
    token,
    engine: args.contains('import piper') ? 'Piper' : 'eSpeak NG',
  );
  final deadline = AiDeadline(const Duration(seconds: 75));
  final read = SpeechHttp.transport.readBounded(
    stream: process.stdout,
    maximumBytes: limit,
    cancellationToken: token,
    deadline: deadline,
    timeoutMessage: 'The speech engine did not finish in time.',
    tooLargeMessage: 'The speech engine exceeded the output limit.',
  );
  unawaited(process.stderr.drain<void>());
  Future<void> send() async {
    process.stdin.add(utf8.encode(text));
    await process.stdin.close();
  }

  try {
    final (bytes, status, _) = await (
      read,
      deadline.wait(
        process.exitCode,
        token,
        timeoutMessage: 'The speech engine did not exit in time.',
      ),
      deadline.wait(
        send(),
        token,
        timeoutMessage: 'The speech engine did not accept the text in time.',
      ),
    ).wait;
    if (status != 0) {
      throw const AiException(
        AiFailureCode.rejected,
        'The local speech engine could not complete the request.',
      );
    }
    return bytes;
  } on ParallelWaitError catch (error) {
    token.throwIfCancelled();
    final Object? cause = switch (error.errors) {
      (
        final AsyncError? output,
        final AsyncError? status,
        final AsyncError? input,
      ) =>
        output?.error ?? status?.error ?? input?.error,
      _ => null,
    };
    if (cause is AiException) throw cause;
    throw const AiException(
      AiFailureCode.rejected,
      'The local speech engine failed.',
    );
  } finally {
    process.kill();
    await waitForSpeechProcess(process, cancellationToken: token);
  }
}
