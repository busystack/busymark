# Nextcloud Notes API coverage

BusyMark requires an advertised Notes API version in major 1 with minor 4 or
later. Notes 6.0.x and 6.1.x are the supported baselines. Connection compatibility
uses the advertised API version. Attachment deletion additionally requires
verified stable Notes application version 6.1.0 or later. An API response
header alone cannot enable deletion.
[Notes 6.0.2 routes](https://github.com/nextcloud/notes/blob/v6.0.2/appinfo/routes.php) ·
[Notes 6.1.1 routes and capabilities](https://github.com/nextcloud/notes/tree/v6.1.1) ·
[Notes API v1](https://github.com/nextcloud/notes/blob/v6.1.1/docs/api/v1.md)

| Operation | BusyMark coverage |
| --- | --- |
| GET `/api/v1/notes` | Conditional collection read with `pruneBefore`, chunk cursors and authoritative final ID inventory. |
| GET filtered or reduced collection | Exact category and `exclude` preserved across chunks. Results are query-scoped projections with field presence, separate from the collection checkpoint. |
| GET `/api/v1/notes/{id}` | Complete 200, conditional 304 with cached base, and unconditional retry if no base is available. Reduced reads keep optional fields and verify the ID when included. |
| POST, PUT, DELETE note | Durable local creation and updates, conditional PUT with quoted ETag, and explicit remote deletion after a fresh review. |
| GET, PUT `/api/v1/settings` | Read and update `notesPath` and `fileSuffix` with server normalization. |
| GET, POST `/api/v1.4/attachment/{id}` | Authenticated category-relative reads and multipart managed uploads. |
| DELETE attachment | Verify app-version support and current note ownership before issuing DELETE. |
| Browser `/note/{id}` | Open ordinary HTTPS web links, preserving the installation prefix and actual server ID. Accept both front-controller and pretty-URL forms on input. |

API paths above are relative to `index.php/apps/notes` within the installation.
Projected entries may omit ID. ID-only entries on a final chunk are continuation
evidence, and projected responses never substitute for a full synchronization
read. The linked-note path uses normal authenticated note retrieval after
local cache lookup.

Portable link generation uses the anonymous public login page's
`modRewriteWorking` configuration to select the URL form. The request is bounded
and follows no redirects. Browser acceptance must verify the intended note ID
and content, since a successful HTTP response can render a different note.
Portable heading-link insertion is unavailable.

See [Nextcloud Notes integration](nextcloud-notes.md) for state and security
contracts and its [verification guide](nextcloud-notes.md#verification) for the
deterministic retrieval tests and authenticated HTTPS fixtures.
