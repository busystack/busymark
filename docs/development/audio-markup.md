# Audio markup and playback

See [Audio in Markdown](../user/editing/audio.md) for authored syntax and controls.

| Contract | Implementation |
| --- | --- |
| [WHATWG audio elements](https://html.spec.whatwg.org/multipage/media.html#the-audio-element) and [source elements](https://html.spec.whatwg.org/multipage/embedded-content.html#the-source-element) | Use a common descriptor in the semantic Markdown tree. Record direct and alternative source occurrences independently. Select only the direct source when it is present. Source elements are void. Boolean playback attributes retain presence semantics. |
| [Web Content Accessibility Guidelines for prerecorded audio](https://www.w3.org/WAI/WCAG22/Understanding/audio-only-and-video-only-prerecorded.html) | Author a nearby text equivalent. Fallback children inside an audio element are preserved separately from the accessible name and transcript. |
| [GStreamer playbin](https://gstreamer.freedesktop.org/documentation/playback/playbin.html) and [playback tutorials](https://gstreamer.freedesktop.org/documentation/tutorials/playback/index.html) | The Linux host supplies native decoder state and a playback transport. The document player validates resources and resolves local paths before passing a file to the transport. |
| [WebKitGTK 4.1](https://webkitgtk.org/reference/webkit2gtk/stable/) and [WebKit's user-gesture media setting](https://webkitgtk.org/reference/webkit2gtk/stable/property.Settings.media-playback-requires-user-gesture.html) | Existing video and offline visualization hosts retain their separate behavior. Audio playback uses direct GStreamer integration. |
| [CSP media-src](https://www.w3.org/TR/CSP3/#directive-media-src) | Portable HTML permits packaged local media and exporter-owned embedded bytes. Enabling external audio adds only emitted HTTPS origins. The writer's output validator enforces the same scope and emitted media never autoplays. |
| [Notes 6.0.2 routes](https://github.com/nextcloud/notes/blob/v6.0.2/appinfo/routes.php) and [Notes 6.1.0 routes](https://github.com/nextcloud/notes/blob/v6.1.0/appinfo/routes.php) | Reuse existing capability-gated attachment upload and read operations under Notes API 1.4. Deletion remains gated by the Notes application capabilities. Keep authored query and fragment suffixes outside the attachment lookup. |
| [Writerside semantic markup](https://www.jetbrains.com/help/writerside/semantic-markup-reference.html) and [downloadable resources](https://www.jetbrains.com/help/writerside/downloadable-resources.html) | Writerside authors use `<resource src="recording.wav"/>` with a file in the configured resources directory. Source HTML audio is preserved with a diagnostic. Writerside HTML export uses downloadable recording links for authored audio. The official builder resource check uses the pinned image in `tools/validate_writerside_conformance.sh`. |

The raw HTML policy and serializer are separate. The parser stores the original
element text and binds exact file offsets to rendered occurrences. The
reference scanner matches source-positioned tokenizer candidates against actual
semantic uses so comments, code and tag-looking prose do not enter file moves
or attachment replacement. Unknown attributes can survive source round trips
without being published as executable HTML.

Local insertion and clipboard file paste emit document-relative references to
existing files. The renderer resolves them within the canonical workspace root
or against an exact external file selected for the document. Private stored
permissions bind the canonical document path and recording path to the
recording's filesystem identity. Each use revalidates that identity. Save As and
workspace moves rebase source and anchor destinations using the authored
spans. A first-save clipboard operation retains its captured media and selection
until the same editing session has a destination path. Local clipboard transfers
reuse trusted paths. A byte-only transfer
requires a native save destination. Nextcloud uses the existing attachment
transaction and resolves provider references through the note context.

On Linux, audio selection uses BusyMark's existing in-process GTK chooser with
its Open action. This gives authoring the actual local pathname. The XDG
FileChooser portal can return a document mount path, which would break a
reference that needs to remain usable outside that mount. The chooser runs
under the application's normal filesystem permissions and strict Snap policy.
[GTK FileChooserDialog](https://docs.gtk.org/gtk3/class.FileChooserDialog.html) · [Snap portal document mounts](https://snapcraft.io/docs/explanation/snap-development/xdg-desktop-portals/#file-chooser-portal-vs-home-interface)

The shared native Open and Save window uses the parent monitor's work area.
It also accounts for window-manager decorations outside the GTK client size.
WAV output uses the standard localized Save action and retains its descriptive
window title. The chooser binds its active slot to the original owner, retires
it before returning a reply, and completes a pending method call once across
response and destroy callbacks. [GDK monitor work area](https://docs.gtk.org/gdk3/method.Monitor.get_workarea.html) · [GTK window geometry hints](https://docs.gtk.org/gtk3/method.Window.set_geometry_hints.html)

The managed audio limit is 100 MiB. Validation of an existing local reference
needs only a regular file and a recognized container header. HTML export uses its existing 16 MiB
per-asset limit, 128 MiB total asset limit and total HTML byte bound. Export
validation counts encoded data URI bytes at the publication boundary.
Container detection selects extensions and MIME values for packaged audio.

## Playback and verification

HTTPS playback uses the document's approved origin and bounded Dart transport.
Finite downloads complete before playback. For lengthless direct audio, validate
the container header and deliver bounded chunks to GStreamer `appsrc` with
backpressure. The decoder receives bytes without a remote URI or credentials.
Seeking, looping and rate changes are unavailable for streaming input.
[GStreamer appsrc](https://gstreamer.freedesktop.org/documentation/app/appsrc.html)

Run the audio and export regressions with the pinned Flutter SDK. The [Linux
workflow](../../.github/workflows/flutter-linux.yml) runs the native end-of-stream
probe and the [native workflow](../../.github/workflows/flutter-linux-native.yml)
covers the decoder matrix and installed media. Verify audible content in a
test-owned sink, stream cancellation, and ended state independently of asset
packaging. Use [export verification](export-verification.md) for offline HTML.
