# Speech engines and provider contracts

BusyMark projects the selected document scope before it calls a provider. Speech
settings and the speech usage ledger are independent of text editing and commit
messages. OpenAI and Gemini use their existing keys in the Linux credential
vault. ElevenLabs uses the single purpose
`busymark.speech.provider-key.elevenlabs` entry through the same vault.

| Engine | Release, endpoint, and local limits |
| --- | --- |
| Speech Dispatcher | Local Unix socket using SSIP. Discover actual output modules and synthesis voices. Play plain UTF-8 with completion notifications. Pause, resume, and cancel address the BusyMark connection. Configured remote or unknown modules require consent. Export is unavailable for this playback service. [SSIP](https://github.com/brailcom/speechd/blob/master/doc/ssip.texi), [spd-say](https://github.com/brailcom/speechd/blob/master/doc/spd-say.texi) |
| eSpeak NG | Supervised official `espeak-ng` with UTF-8 stdin, discovered language voices, explicit rate/pitch and WAV stdout. The strict Snap bundles the CLI and its voice data. The standalone package uses the host's `espeak-ng` and `espeak-ng-data` packages. [eSpeak NG CLI](https://github.com/espeak-ng/espeak-ng/blob/master/src/espeak-ng.1.ronn) |
| Piper | Unmodified OHF Voice `piper-tts` and official wheel dependencies from the [packaging lock](../../snap/speech-python/requirements-cp314-amd64.txt). The first-party helper loads the configured model once per job and uses stdin/stdout with `PiperVoice.synthesize_wav`. No local HTTP port is opened. [Released Python API](https://github.com/OHF-Voice/piper1-gpl/blob/v1.8.0/docs/API_PYTHON.md), [released HTTP API](https://github.com/OHF-Voice/piper1-gpl/blob/v1.8.0/docs/API_HTTP.md) |
| Gemini Developer API | `gemini-3.8-flash-lite-tts` and `gemini-3.8-flash-tts` with `POST /v1beta/interactions`. The input contains spoken text and optional `speech_metadata`. Unary requests explicitly select WAV. Streaming selects linear PCM and requires a completed interaction. The adapter checks audio metadata and bytes, sends `store:false` and discovers prebuilt voices. BusyMark splits input at a lower 2,048-byte bound. [Speech API](https://aistudio.google.com/docs/speech-generation), [Flash-Lite limits](https://aistudio.google.com/docs/models/gemini-3.8-flash-lite-tts), [pricing](https://aistudio.google.com/docs/pricing#gemini-3.8-flash-lite-tts) |
| OpenAI | `gpt-realtime-2.1-mini`, authenticated WebSocket `/v1/realtime`. Text-only out-of-band requests negotiate 24 kHz mono PCM, with automatic turns and tools disabled. A completed response, correlated audio, and transcript agreement are mandatory. Transcript comparison tolerates case, punctuation and specified small English/French number forms, with signed and structured numeric values checked separately. The client caps input at 600 bytes and output at 1,536 tokens per request. [Migration](https://developers.openai.com/api/docs/guides/text-to-speech), [client events](https://developers.openai.com/api/reference/resources/realtime/client-events), [server events](https://developers.openai.com/api/reference/resources/realtime/server-events), [pricing](https://developers.openai.com/api/docs/models/gpt-realtime-2.1-mini#pricing) |
| ElevenLabs | Account metadata through `GET /v1/models` and paginated `GET /v2/voices`. Synthesis uses `POST /v1/text-to-speech/{voice_id}` or its `/stream` route with `xi-api-key`. BusyMark requests 24 kHz PCM and uses the lower of its 1,800-byte input limit and any discovered bound. A language code is sent only when valid for the workflow. [Models](https://elevenlabs.io/docs/api-reference/models/list), [voices](https://elevenlabs.io/docs/api-reference/voices/search), [speech](https://elevenlabs.io/docs/api-reference/text-to-speech/convert), [streaming](https://elevenlabs.io/docs/api-reference/text-to-speech/stream) |
| Ollama | Linux speech is present for LFM3 Audio/Omni since v0.40.13. Phonon still requires Apple Silicon. The adapter uses a loopback-only origin, `/api/version`, `/api/show` for speech capabilities, and `POST /v1/audio/speech` for an explicit WAV request. [v0.40.13](https://github.com/ollama/ollama/releases/tag/v0.40.13), [v0.40.18 contract](https://github.com/ollama/ollama/blob/v0.40.18/docs/capabilities/speech.mdx), [models](https://ollama.com/library/lfm3-audio) |

## Local voices

Download pinned voices in Settings → Speech. A Piper pack contains its ONNX
model, paired JSON configuration, original `MODEL_CARD` and provenance. BusyMark
checks the complete pack, then loads the model and synthesizes a short sample
through the bundled Piper runtime before publishing it. Local imports require
the same payload files and record their own sizes and checksums. Voice IDs are
stable across updates and migration. See [optional resource storage and
lifecycle](linux-development.md#optional-resource-storage).

The built-in catalogue pins [piper-voices revision
cf910fb](https://huggingface.co/rhasspy/piper-voices/tree/cf910fb59f1d79ab3b625a63993a108751c6c25d).
Joe's own recordings and its rdh base use CC0. Siwis uses CC BY 4.0 for both
the SIWIS recordings and the Hi-Fi TTS reader 92 base. The pinned cards name
the actual retrained base. Preserve cards and attribution and review licensing
when adding a voice. [Piper licensing](https://github.com/OHF-Voice/piper1-gpl/blob/main/docs/LICENSING.md),
[Piper training chains](https://github.com/OHF-Voice/piper1-gpl/blob/main/docs/COMMERCIAL_USE.md).

An imported voice's JSON selects the phonemizer as well as the sample rate,
speaker mapping and inference defaults for its ONNX graph. BusyMark uses the
Python runtime for this contract. The locked wheel includes Tashkeel for
Arabic eSpeak input and Nakdimon with Hebrew-to-IPA conversion for
`phoneme_type: hebrew`. Both use the same CPU ONNX Runtime as the voice. The
released C++ runtime uses different preprocessing. Its eSpeak path lacks
Tashkeel, and its JSON parser can interpret an unknown `phoneme_type` as
literal text phonemes. A successful load or nonempty WAV therefore cannot
establish that an imported voice works. [Python phonemization](https://github.com/OHF-Voice/piper1-gpl/blob/v1.8.0/src/piper/voice.py),
[C++ phoneme types](https://github.com/OHF-Voice/piper1-gpl/blob/v1.9.3/libpiper/include/piper_impl.hpp).

## Configuration and discovery

The saved speech backend is the default for new Read Aloud operations. Speech
Settings edits one provider’s saved options at a time. Read Aloud offers local
engines that pass availability checks and cloud providers that have the
required stored configuration. Cloud accounts remain unverified. The saved
default retains its availability status even when another provider is chosen.
The dialog builds the plan again with the chosen provider’s language. A
completed recording retains its provider and options until the dialog closes.
Availability checks send no narration text.
The shared API key editor reads credential status through the vault and
invalidates discovery when a key changes.

Gemini metadata discovery intersects `GET /v1beta/models` with the two models
using the implemented 3.8 TTS contract. Voice discovery requests prebuilt voices from
`GET /v1beta/voices` with `page_size=1000`, follows `next_page_token`, and
preserves each `id` for synthesis. Both discovery operations have independent
25-second deadlines. Response bodies are limited to 2 MiB per page and repeated
or excessive continuation tokens are rejected. Successful models and voices
are retained independently. Provider errors only expose the failed stage,
classified reason, and HTTP status. [Model list](https://aistudio.google.com/api-reference/models/list-models),
[voice list](https://aistudio.google.com/api-reference/voices/list-voices),
[speech generation](https://aistudio.google.com/docs/speech-generation).

## Composition and cancellation

The service submits bounded grapheme-safe chunks in order and normalizes
signed 16-bit PCM to 24 kHz mono. Locally inserted PCM silence represents
structural pauses. The assembled audio has one WAV header. Full synthesis
results can be replayed and saved without another request. Explicit retry can
reuse completed chunks from the same bounded job. The partial cache lives in
the job's service instance. Provider responses are never automatically retried
or routed to a different provider. The WebSocket cancellation command names the
precise out-of-band response. The local process supervisor terminates only its
owned subprocess.

Read Aloud holds the completed recording for playback, atomic WAV publication
to a native save destination, and document insertion. A local insertion reuses
the verified saved file or requests a save destination, then applies the markup
only while the captured document and source revision are current. Nextcloud
insertion publishes the result through the note attachment transaction. System
speech uses the live transport for the same scope and exposes playback controls.

The service meters each dispatched billable request. Terminal Realtime usage
is retained when the response is incomplete, cancelled, or rejected by the
transcript check. Interrupted requests without provider counters remain
unreported. Replaying a whole result or resuming from a cached chunk emits no
second usage record. Existing monthly job totals are retained alongside the
new request totals. ElevenLabs account discovery is shared across Settings and
generation for the same credential during the session. If the account catalog
is absent when the user first starts generation, BusyMark reads model metadata
before preparing any synthesis requests. The model's documented character
limit is applied conservatively as a UTF-8 byte limit. [Realtime
server events](https://developers.openai.com/api/reference/resources/realtime/server-events) ·
[ElevenLabs model discovery](https://elevenlabs.io/docs/api-reference/models/list)

## Reproducing qualification

`test/src/speech_provider_test.dart` uses in-process HTTP and WebSocket fixtures
for discovery, framing, format validation, quota, completion, cancellation
and transcript rules. `tools/speech_local_qualification_test.dart` exercises
official installed engines. Supply `SPEECH_LOCAL_ENGINE` and a private
`SPEECH_LOCAL_EVIDENCE_DIR` as Dart defines. The Piper probe accepts
`SPEECH_LOCAL_EXECUTABLE` and can prepare a voice when
`SPEECH_INSTALL_VOICE=true`. Use `SPEECH_LOCAL_LANGUAGE=fr` to exercise the
French Unicode sample and the pinned Siwis voice.
Use `SPEECH_TEST_PIPER_FAILURES=true` with the Piper probe to exercise missing
and corrupt models, cancellation, and owned worker cleanup on Linux.

For a Piper runtime substitution, exercise both catalog voices and existing
imports with their original model and JSON. Include undiacritized Arabic and
Hebrew, multi-speaker defaults, different sample rates, and invalid configs.
Compare pronunciations or phoneme sequences as well as WAV output. Exercise
preview, Read Aloud, export, and cancellation with installed voices offline.
Keep experimental models and recordings outside the repository.

For Speech Dispatcher playback, run an owned daemon in the foreground with
its own PID file, private runtime directory, config directory and Unix socket
named `system.sock` in the evidence directory. Configure the released eSpeak
NG module with a test-owned PCM sink. An ALSA `file` PCM with a `null` slave
can write raw signed 16-bit mono frames without using the desktop audio device.
Set `SPEECHD_ADDRESS=unix_socket:<evidence directory>/system.sock` in the test
environment and pass `SPEECH_LOCAL_ENGINE=system` and `SPEECH_SYSTEM_PLAY=true`.
The fixture opens two connections, pauses, resumes and cancels the first
connection's message, and requires completion on the second. Capture the
second message's PCM, confirm its content, and terminate the owned daemon.
This verifies client isolation on a standalone host. In a strict Snap,
BusyMark also probes the owning session's canonical
`/run/user/<uid>/speech-dispatcher/speechd.sock` when Snapd assigns the
instance its own runtime subdirectory. The connected `desktop-legacy`
interface permits the owning user's socket under the supported Snap policy. Discovery still verifies the
running service, and eSpeak NG and Piper are available without a system
speech daemon. [Released Snapd AppArmor rule](https://github.com/canonical/snapd/blob/2.78/interfaces/builtin/desktop_legacy.go)

`tools/speech_cloud_qualification_test.dart` is outside the normal test corpus.
It accepts explicit provider, language, private evidence directory, credential
file path and pricing check date. First read the current official pricing
pages. The process reads the credential directly, locks one shared ledger
through each request, reserves a conservative maximum, and writes only
redacted usage and synthetic test audio. Retain reservations with unknown
billing.
