# Repositories and workspace trust

**Commit** and **Git Log** are sidebar choices in a Folder or Writerside project.
Selecting either starts repository discovery. A standalone Markdown document or
Nextcloud Notes workspace has no Git sidebar.

## Open, initialize or clone

- To use an existing repository, open its working-tree root through **Open
  Folder or Writerside Project**. This also works for linked worktrees. If
  BusyMark finds an enclosing repository, it asks you to open that root.
- In a folder without a repository, choose **Initialize here…**, review the
  folder and optional initial branch, then confirm. This creates Git metadata.
  Stage files explicitly when you are ready to commit.
- Choose **Clone repository…**, enter the remote and review the destination,
  optional branch and submodule choice before starting. If a failed clone
  leaves a directory, inspect it before retrying.

## Trust and credentials

An untrusted repository’s **Commit** panel displays **Trust workspace**.
**Git Log** supports restricted read-only inspection. Trust enables operations
such as worktree status, staging, committing and reviewed updates. Grant it
only for a repository whose configuration you trust. Git operations apply
to the entire repository and may run configured hooks, filters, credential
helpers or signing tools.

Use **Revoke repository trust** in Git actions or **Settings → Privacy →
Clear trusted Git workspaces** to remove permission. Git uses the available
credentials and signing configuration. See
[Git credentials under Snap](../getting-started/snap-confinement.md#git-credentials-and-signing)
for desktop access limits.
