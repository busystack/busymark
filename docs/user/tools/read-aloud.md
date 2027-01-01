# Read Aloud

Open **Read aloud** from the Main menu, Actions search, or a text editor’s
context menu when text is selected. The outline can open it for a section.
Source and Editor use the current buffer, including unsaved edits and
selections that span multiple blocks. Choose the current selection, block,
section, or document and review the narration preview before selecting **Play**.
If BusyMark cannot map a selection, the preview explains the problem. Choose
another scope explicitly to continue.
A section ends at the next heading of the same or higher level. Read-only
documents support narration and independent audio saving when the selected
engine produces a recording. The default provider is **eSpeak NG**.

Change **Speech provider** in the dialog to use another configured provider for
this operation. Each provider uses its saved voice, model and applicable
language. The menu offers available local engines and configured cloud
providers. A cloud key allows an attempt and leaves the account unverified.
The dialog keeps the saved default visible with its status and offers a
separate shortcut to Speech Settings.
The next Read Aloud operation starts with the default again.
The dialog shows the text that will be spoken and the omitted content. The
default projection reads heading titles, visible text and descriptive link
labels, inline code, quotations, tables with column labels, task states and
image descriptions. It skips code blocks, bare links, footnotes, math, hidden
content and existing media. In **Settings → Speech**, choose which content to
read and whether to read link labels, labels and URLs, or skip links. Paragraph
and heading pauses default to 220 ms and 450 ms. Set a **Generated audio
filename** to prefill the save dialog.

Writerside narration uses the active instance’s resolved content, including
variables and includes. In XML topics, **Block** selects the innermost block
at the cursor and **Section** selects the enclosing chapter. The transcript
uses the topic switcher’s default variant. It starts with the first available
tab and uses the same tab key in later sets with the same group name. It
includes text in collapsed sections and applies the usual code-block rule to
collapsed code. Partial XML selections use the authored text positions. When
an expansion or encoded value cannot be mapped safely, the transcript reports
the omission. [Writerside conditional content](https://www.jetbrains.com/help/writerside/conditional-content.html),
[tabs](https://www.jetbrains.com/help/writerside/tabs.html),
[collapsible elements](https://www.jetbrains.com/help/writerside/collapsible-elements.html).

A completed recording stays available for replay, saving and insertion. Use
**Save audio** to choose a WAV filename and location. **Insert audio** adds a
standard HTML audio reference after the chosen passage in editable Markdown.
It uses a recording you already saved or asks where to save it first. In a
Nextcloud note, insertion adds a note attachment. Playback controls, saving and
insertion reuse the completed synthesis. You can still save the recording if
the source changes while the job is running. The passage remains in the
document as the text alternative.

## Set up a voice

Open **Settings → Speech**. These choices are independent of text editing and
commit-message AI. **Default provider** sets the initial choice in Read Aloud.
**Configure provider** shows the options for the provider you want to change
or test. BusyMark keeps each provider’s settings.

- **eSpeak NG** works offline with the available installed voices. It supports
  synthesis speed and pitch and exports PCM WAV.
- **Piper** uses a local ONNX voice with its paired configuration and
  `MODEL_CARD`. Choose an available voice or explicitly install a voice listed
  with its download size and license. Installed voices work offline and show
  their local size. Use **Update** when a newer version is offered, or remove a
  pack from the same settings page. To import a voice, choose its `.onnx` file
  with the matching `.onnx.json` and `MODEL_CARD` in the same folder.
- **System speech** connects to the active user's Speech Dispatcher service.
  Availability and voices depend on the installed service and its modules.
  Unverified modules may use a network service. The dialog asks before reading
  with such a module. System speech produces live playback. Strict Snap
  installations can use bundled eSpeak NG or Piper for WAV generation.
- **Gemini**, **OpenAI**, and **ElevenLabs** require a configured account
  credential and explicit generation. Use **Add API key** when the secure vault
  has no saved credential. **Replace API key** and **Remove API key** appear
  when a key is saved. The secure keys for Gemini and OpenAI are shared with
  AI Settings. Replacing or removing either key affects both features.
  ElevenLabs has its own secure entry.
- **Ollama** uses a compatible speech model installed on the local runtime.
  Discover available models before selecting a voice.

Use **Discover engines and voices** to update the available choices for the
provider being configured. Where the provider lists models and voices
separately, a partial result retains the available choices and shows the
discovery error. **Generate voice sample** opens a short example for explicit
playback or synthesis with that provider. Voice selection and editing
preferences do not generate audio. Playback speed applies to audio already
generated. Synthesis speed affects the next recording, and the field displays
the selected provider's accepted range.

## Cloud generation and privacy

Confirm the selected provider, spoken text and size before generating. Cloud
providers may charge for accepted requests, including requests cancelled after
submission. Use the pricing link in the dialog to check current rates and the
account’s terms. The result shows provider-reported usage when available. The
monthly totals in Speech settings count each submitted generation request,
including reported usage from rejected or cancelled results. A request whose
usage is unavailable is reported separately. Reusing completed chunks adds no
request. Actual charges are available from the provider.

BusyMark uses local semantic projection for Markdown. OpenAI Realtime returns
a transcript along with audio. BusyMark checks that transcript against the
requested text and surfaces substantial differences as a failed result.
Review generated speech before sharing.

See [Audio in Markdown](../editing/audio.md) for editing, storage and export behavior.
