# Changelog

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
- Move the primary Linux build and CI baseline to Ubuntu 26.04 and the shipping
  Snap recipe to core26.
