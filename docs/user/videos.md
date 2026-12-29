# Writerside videos

BusyMark recognizes Writerside's semantic `<video>` element in Writerside
Markdown and XML `.topic` files.

## Sources

YouTube and Vimeo videos use an HTTPS URL:

```xml
<video src="https://youtu.be/BeJu9bMPLGU"/>
<video src="https://vimeo.com/76979871"/>
```

Local video files belong in the effective Writerside images directory. A local
video needs a preview image with the same basename, or an explicit
`preview-src`:

```xml
<video src="sample.mp4"/>
<video src="sample.mp4" preview-src="posters/sample-preview.png"/>
```

For the first example, BusyMark looks for `sample.png` beside `sample.mp4`.
Imported Writerside topics copy both the local video and an explicit preview
image. Missing sources and preview images appear in document diagnostics.

BusyMark accepts the documented `width`, `height`, `mini-player`, and
`border-effect` presentation attributes in its embedded player:

```xml
<video src="sample.mp4"
       preview-src="sample.png"
       width="640"
       height="360"
       mini-player="true"
       border-effect="rounded"/>
```

Other Writerside attributes remain intact for the official Writerside build
pipeline. BusyMark does not reinterpret ordinary Markdown `<video>` HTML as a
Writerside element.

## Reading, playback and export

Reading and Editor show a poster until you press **Play**. YouTube thumbnails are loaded
from YouTube's image host, while Vimeo thumbnails are resolved through Vimeo's
official oEmbed endpoint. An explicit `preview-src` overrides the provider
thumbnail. Supported local files play offline.
YouTube and Vimeo posters and players require a network connection.
`mini-player="true"` hides controls other than play/pause.

Use supported HTTPS providers or a local path inside the project's media
directories. PDF export shows a local poster or a readable fallback and links
the HTTPS source when available. HTML export keeps remote videos as links.

The syntax follows JetBrains' [Writerside video documentation](https://www.jetbrains.com/help/writerside/videos.html)
and [semantic markup reference](https://www.jetbrains.com/help/writerside/semantic-markup-reference.html).
