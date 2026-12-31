# Changelog

## 0.9.0

- Use the smaller Git 2.56.0 runtime from busystack_git v0.1.2 in Linux
  packages. The strict Snap ships one Git distribution.
- Show shared BusyStack library versions from the dependency lockfile bundled
  with the application.

## 0.8.0

- Add standard HTML audio authoring and playback for Markdown, with local files,
  source fallback, permission-gated HTTPS media, and portable HTML export.
- Add Read aloud with playback, WAV saving and insertion from one narration of
  the current document. Local audio insertion keeps existing recordings in place.
- Add Speech settings for local voices, secure provider credentials, narration
  rules and WAV output.
- Resume audio paste after the first save, remember individually approved
  external recordings, and add an Options menu for audio elements in Editor.
- Read Aloud uses the captured selection across paragraphs and offers a provider
  choice for each operation. Gemini discovery retains separate model and voice
  results. AI and Speech share the same API key controls and secure storage.
- Refine with AI gives the instruction the first field, keeps modification and
  context scopes independent, and combines previews for identical content.
- Preserve narration selections across tables and media, map text beside links
  to its authored position, and keep the replacement range when audio file
  paste needs a first save. Read Aloud lists configured provider alternatives.
- Move the primary Linux build and CI baseline to Ubuntu 26.04 and the shipping
  Snap recipe to core26.
