import 'package:xml/xml.dart';
import 'package:xml/xml_events.dart';

import '../app/app_settings.dart';
import '../assets/asset_ingestion_service.dart';
import 'clipboard_paste_resolver.dart';
import 'source/source_commands.dart';
import 'structured_clipboard_paste.dart';
import '../markdown/markdown_front_matter.dart';
import '../markup/markdown_mode.dart';
import '../clipboard/clipboard_insertion.dart';
import '../clipboard/clipboard_models.dart';

/// Assets remain provisional until the whole selection has been accepted by
/// the destination. Never fall back to a caption after failing to copy media.
class ClipboardDocumentContent {
  ClipboardDocumentContent({
    required this.request,
    required this.isCurrent,
    required this.imageLabel,
    this.service = const AssetIngestionService(),
    this.mode = MarkdownMode.commonMark,
    this.xml = false,
  });

  final AssetIngestionRequest request;
  final AssetIngestionService service;
  final bool Function() isCurrent;
  final String imageLabel;
  final MarkdownMode mode;
  final bool xml;
  final assets = <IngestedAsset>[];

  Future<String> prepare(List<BusyMarkClipboardPayload> items) async {
    final parts = <String>[];
    for (final item in items) {
      if (!isCurrent() || !item.mediaComplete) throw const FormatException();
      final snapshot = BusyMarkClipboardSnapshot.fromPayload(item);
      final candidate = const BusyMarkClipboardPasteResolver()
          .resolve(
            snapshot: snapshot,
            mode: BusyMarkPasteMode.normal,
            destination: BusyMarkPasteDestination.markdownSource,
            markdownMode: mode,
          )
          .candidates
          .firstOrNull;
      String? part;
      switch (candidate) {
        case BusyMarkImagePasteCandidate(:final bytes, :final displayName):
          final asset = await service.ingestBytes(
            bytes: bytes,
            suggestedFileName: displayName ?? 'clipboard-image.png',
            request: request,
            origin: AssetIngestionOrigin.screenshotPaste,
          );
          assets.add(asset);
          part = xml
              ? SourceCommands.writersideImageReference(
                  alt: imageLabel,
                  sourceReference: asset.markdownPath,
                )
              : SourceCommands.imageReference(
                  alt: imageLabel,
                  sourceReference: asset.markdownPath,
                );
        case BusyMarkStructuredPasteCandidate(:final fragment):
          final paste = StructuredClipboardPaste(fragment, snapshot);
          if (!paste.canPrepare(service, supportsAudio: !xml) ||
              xml && fragment.mediaPaths.isNotEmpty) {
            throw const FormatException();
          }
          final result = await paste.run(
            service: service,
            request: request,
            isCurrent: isCurrent,
            localAudio: null,
            insert: (rebased) {
              final markdown = rebased.serializeFor(
                destinationMode: mode,
                destinationFilePath: request.documentFilePath,
              );
              part = xml ? _paragraphs(item.text ?? markdown) : markdown;
              return ClipboardPasteResult.inserted;
            },
            finalize: (published) async => assets.addAll(published),
            onError: (_) {},
          );
          if (result != ClipboardPasteResult.inserted) {
            throw const FormatException();
          }
        case BusyMarkSourceTextPasteCandidate(:final text):
        case BusyMarkPlainTextPasteCandidate(:final text):
          if (item.mediaBytes.isNotEmpty) throw const FormatException();
          part = xml ? _paragraphs(text) : text;
        default:
          throw const FormatException();
      }
      if (part == null || part!.isEmpty || !isCurrent()) {
        throw const FormatException();
      }
      parts.add(part!);
    }
    if (parts.isEmpty) throw const FormatException();
    return parts.join(xml ? '\n  ' : '\n\n');
  }

  String _paragraphs(String value) {
    if (RegExp(r'[\x00-\x08\x0b\x0c\x0e-\x1f\ufffe\uffff]').hasMatch(value)) {
      throw const FormatException();
    }
    return value
        .split(RegExp(r'\r\n?|\n'))
        .map((line) => '<p>${XmlText(line).toXmlString()}</p>')
        .join('\n  ');
  }

  Future<void> rollback() => service.rollbackAll(assets);
}

/// Splice at source offsets so comments, entities, metadata and line endings
/// outside the edit keep their exact spelling.
({String text, int caret}) insertClipboardContent(
  String source,
  String content,
  ClipboardInsertionPosition position, {
  bool xml = false,
  bool writerside = false,
}) {
  final first = position == ClipboardInsertionPosition.beginning;
  final eol = source.contains('\r\n') ? '\r\n' : '\n';
  final bom = source.startsWith('\ufeff') ? 1 : 0;
  var offset = first && !xml
      ? bom + frontMatterEndOffset(source.substring(bom))
      : source.length;
  var end = offset;
  String prefix = '', suffix = '';
  if (xml) {
    final document = XmlDocument.parse(source);
    if (document.rootElement.name.qualified != 'topic') {
      throw const FormatException();
    }
    final events = parseEvents(
      source,
      withLocation: true,
      validateNesting: true,
    );
    final root = events.whereType<XmlStartElementEvent>().first;
    if (root.isSelfClosing) {
      offset = root.stop! - 2;
      end = root.stop!;
      prefix = '>$eol  ';
      suffix = '$eol</topic>';
    } else {
      var beginning = root.stop!;
      var ending = events.whereType<XmlEndElementEvent>().last.start!;
      var depth = 0;
      for (final event in events) {
        if (event is XmlStartElementEvent) {
          if (depth == 1 && event.name == 'seealso') {
            ending = event.start!;
            break;
          }
          if (!event.isSelfClosing) depth++;
        } else if (event is XmlEndElementEvent) {
          depth--;
          if (depth == 1 && event.name == 'title') beginning = event.stop!;
        }
      }
      end = offset = first ? beginning : ending;
      prefix = '$eol  ';
      suffix = eol;
    }
  } else {
    if (first && writerside) {
      final heading = RegExp(
        r'^[ \t\r\n]*#[ \t]+[^\n]*(?:\n|$)',
      ).firstMatch(source.substring(offset));
      if (heading != null) {
        offset += heading.end;
        end = offset;
      }
    }
    if (offset > bom) {
      prefix = source[offset - 1] == '\n' ? eol : '$eol$eol';
    }
    if (offset < source.length) {
      suffix = '$eol$eol';
    } else if (source.endsWith('\n') && !content.endsWith('\n')) {
      suffix = eol;
    }
  }
  final next = source.replaceRange(offset, end, '$prefix$content$suffix');
  if (xml) XmlDocument.parse(next);
  return (text: next, caret: offset + prefix.length + content.length);
}

String? clipboardRecordPreview(BusyMarkClipboardPayload item) {
  var text = item.displayText;
  if (item.kind == BusyMarkClipboardContentKind.richText &&
      item.sourceText == null) {
    final candidate = const BusyMarkClipboardPasteResolver()
        .resolve(
          snapshot: BusyMarkClipboardSnapshot.fromPayload(item),
          mode: BusyMarkPasteMode.normal,
          destination: BusyMarkPasteDestination.markdownSource,
        )
        .candidates
        .firstOrNull;
    if (candidate is BusyMarkStructuredPasteCandidate) {
      text = candidate.fragment.markdown;
    }
  }
  return text;
}
