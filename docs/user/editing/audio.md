# Audio in Markdown

Choose **Insert audio** beside **Image** and **Inline image** in the Editor
toolbar of an editable Markdown document. The command is also available in the
command palette and keyboard shortcut settings. Choose
an existing audio file or enter an HTTPS URL.

For a local document, BusyMark adds a relative reference to the selected file
at its existing location. Source and Editor also accept recordings from the
clipboard and through drag and drop. BusyMark opens the regular document save
dialog when an untitled document needs a location for the reference. File and
structured paste resume at the captured caret or replace the captured
selection after you save the document. When the clipboard contains recording
bytes alone, choose a filename and destination before BusyMark inserts the
reference.

Nextcloud Notes attaches a selected local recording to the note. Remote HTTPS
URLs remain external references. Cached attachments play offline in BusyMark.

## Markup and options

New recordings use standard HTML with controls and no preload.

```html
<audio controls preload="none" src="media/recording.wav"></audio>
```

For ordered alternatives, leave off `src` on the audio element. You can include
a download link as fallback and put a transcript or text equivalent next to
the player.

```html
<audio controls preload="none" aria-label="Recorded introduction">
  <source src="media/introduction.ogg" type="audio/ogg; codecs=opus">
  <source src="media/introduction.mp3" type="audio/mpeg">
  <a href="media/introduction.mp3">Download the recording</a>
</audio>
<p><a href="transcript.md">Read the introduction transcript</a></p>
```

A direct `src` takes precedence over all nested sources. Boolean HTML attributes
are enabled by their presence. Remove `controls`, `loop`, or `muted` to switch
that property off. For example, writing `controls="false"` still enables
controls. Reading omits controls if the element does not declare them.

Use **Options → Edit HTML** in Editor to change the source markup, order of
alternatives, MIME hints, accessible label, or authored settings. The same
markup is available directly in Source. Inline audio has one selection position
in Editor, so adjacent text and table cells remain editable. Copying audio
between local documents keeps the recordings in place and rebases source,
download and transcript links. BusyMark fetches uncached Notes attachments
through the original note's account before copying. A missing attachment
prevents Normal Paste from inserting a broken audio element. Use **Open Audio
Externally** to open the recording in the system handler. **Show in Folder** is
available for local recordings. **Remove Audio** is an undoable document edit
that leaves the recording available for other references and document history.

## Playback

Select **Play** in Reading or Editor. The player shows elapsed time and the
duration when the decoder can determine it. Seek and playback rate appear or
become available when supported. Use the volume and mute controls without
editing the Markdown. To persist looping, add the `loop` attribute in the
markup.

Opening a document never starts a recording. For external HTTPS audio,
BusyMark asks before contacting the origin. Permission applies to that
document visit. BusyMark checks redirects against the approved origin. Finite
responses with a declared size download before playback, up to 100 MiB in two
minutes. A direct audio response without a declared size can play as it
arrives, up to 100 MiB or 30 minutes. An idle stream times out after 15 seconds.
Use **Cancel** to close a live stream. After a stream ends, **Play** opens a new
request from the beginning. Live streams have no seek, playback rate or loop
controls. Playlist protocols
such as HLS and DASH are unsupported. Switching documents pauses the active
recording.
Starting a different recording or narration transfers the in-app transport.

The document or workspace folder is the default boundary for local audio.
Selecting a file outside that boundary authorizes that exact recording for
the document. BusyMark remembers the permission in its private storage and
checks the canonical recording and file identity when you open it again. A
different document or a replacement recording needs its own approval. Local
references can point to recordings larger than the managed attachment limit.

File types recognized for audio include MP3, WAV, Ogg, FLAC, AAC, M4A and WebM.
Playback depends on the codec inside the container. A corrupt file or
unsupported codec can fail even if its extension looks right. If no authored
alternative plays, check the file, access permissions and codec, then use
**Retry**.

## Narration and export

[Read aloud](../tools/read-aloud.md) uses the spoken text from the document. Engines that
produce a recording let you replay that result, save a WAV to a location you
choose, and insert a reference. Keep the original passage near a generated
recording as its text equivalent.

[HTML export](../export/html.md) can package local audio as relative companion
files or embed it in a single file. It leaves remote recordings as links by
default. PDF uses a recording label and available text or a portable link.

The official Writerside builder supports downloadable resources. Put a
recording in the project's configured resources directory and use
`<resource src="recording.wav"/>` in the topic. Writerside does not define
an interactive audio element. For a Writerside topic, use **Save audio** in
Read Aloud before you add the WAV as a resource.
