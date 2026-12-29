# Export verification

This is the maintained verification procedure for BusyMark's PDF and HTML
export paths. User-facing settings and limitations are documented in
[PDF export](../user/pdf-export.md), [HTML export](../user/html-export.md), and
[Writerside PDF export](../user/writerside-pdf-export.md).

## Publication contracts

Capture export settings, source and metadata together. Use the selected
Writerside instance for instance-wide defaults. Persist only the PDF cover
toggle. Keep the cover text in the immutable request. PDF and HTML share
validated options where applicable and use independent render and destination
preparation. The progress session owns its cancellation and completion.
Stage assets and validate output before publication. Cancellation, layout
errors and failed output checks preserve an existing destination.

See [Linux development](linux-development.md#build-from-source) for the build
used below. Run the repository tests with the actual bundled tools for render
paths.

## PDF front matter and actual rendering

Set the bundled compiler path explicitly; skipped rendering tests do **not**
verify pagination. Poppler’s `pdftotext`, `pdftohtml`, `pdfinfo`, and `pdffonts`
provide text, link destinations, geometry, and font inspection:

```bash
export BUSYMARK_TYPST_PATH="$PWD/build/linux/x64/release/bundle/libexec/busymark/typst"
export BUSYMARK_D2_PATH="$PWD/build/linux/x64/release/bundle/libexec/busymark/d2"
flutter test --no-pub test/src/pdf_title_page_test.dart \
  test/src/pdf_title_page_ui_test.dart test/src/pdf_front_matter_render_test.dart \
  test/src/pdf_export_options_render_test.dart
flutter test --no-pub
```

Verify body-page placement for all cover/TOC combinations, using body text
to identify physical pages. Check multipage outlines, displayed destination
numbers, heading links and bookmarks. Exercise both body fonts, orientation,
margins, CJK wrapping and overwide unbreakable text. A layout error must preserve
an existing PDF byte for byte. Install `fonts-noto-cjk` for the CJK tests in
their isolated compiler bundle.

The title page counts as physical page 1 but never emits running text or its
visible number. Subsequent pages obey configured header/footer placement and
the physical-first-page preference. Logical numbering stays enabled so the TOC
retains destination numbers even with visible numbers off. Oversized cover
content must fail clearly; failure and cancellation must preserve an existing
destination. Keep the existing anchor, list, module-resolution, diagram, and
HTML regression suites enabled.

For visual review, optionally set `BUSYMARK_PDF_ARTIFACTS` to a fresh temporary
directory while running the front-matter tests, then render representative
cover, TOC, and body pages with `pdftoppm -png`. Inspect wrapping, margins,
clipping, overlap, empty optional fields, blank pages, and typography isolation.
Record actual pass/failure/skip counts separately, including the compiler used;
a passing model or template-string test is not a substitute for rendered output.

## Release product-path smoke

The release-only smoke entry point is gated by `BUSYMARK_RELEASE_SMOKE=1`. Write
artifacts to a fresh temporary directory:

```bash
verification_dir="$(mktemp -d)"
report="$verification_dir/report.json"
BUSYMARK_RELEASE_SMOKE=1 \
  xvfb-run -a env GDK_BACKEND=x11 \
  LIBGL_ALWAYS_SOFTWARE=1 build/linux/x64/release/bundle/busymark \
  --visualization-release-smoke="$report"
```

Require a successful exit, `"ok": true` in `report.json`, non-empty PDF output,
and the expected Markdown and Writerside HTML directories. Attach relevant artifacts to the qualification run.

## Relocated browser verification

`tools/verify_html_export_browser.py` copies the generated HTML away from its
source location, opens it through both `file:` and a local HTTP server, and
checks offline resources, navigation, anchors, print behavior, color schemes,
custom CSS, CSP enforcement, layout, and actual decoding of the generated WAV. It requires Selenium, Chromium or
Chrome, Firefox with geckodriver, and `pdftotext`:

```bash
browser_output="$verification_dir/browser"
python3 tools/verify_html_export_browser.py "$verification_dir" \
  --output "$browser_output"
```

The browser report includes the observed audio duration, advancing playback
position and pause state for each Markdown packaging variant. The audio is
muted in this browser check. The native acceptance session verifies the
application's own acoustic output through a test-owned sink.

Verify the Writerside downloadable audio convention with the pinned official
builder and a fresh temporary project.

```bash
tools/verify_writerside_audio_resource.sh
```

Review `browser-report.json` and representative screenshots in the output
directory. No unexpected external request is acceptable. Browser checks do not
replace a manual inspection of representative PDF and HTML documents, and they
do not certify physical-printer or assistive-technology behavior.

## CI environment

The [Linux workflow](../../.github/workflows/flutter-linux.yml) declares the
browser, Poppler, renderer and X11/Wayland test prerequisites and compiled
checks. The [native acceptance workflow](../../.github/workflows/flutter-linux-native.yml)
covers the installed artifacts. See [application smoke tests](application-smoke-tests.md).
