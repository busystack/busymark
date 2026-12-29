# Changes, commits and branches

## Review and stage changes

Open **Commit** in a [trusted workspace](repositories-and-trust.md#trust-and-credentials).
Review changes by path and open a row’s comparison. The tree groups files
under **Staged**, **Unstaged**, **Untracked** and **Conflicts** as applicable.
Save editor changes before staging them. A file can appear in both the
staged and unstaged groups.

- Use the file actions to stage or unstage files. Folder and group actions
  include the eligible paths under them. Use **Stage selected lines** and
  **Unstage selected lines** on eligible text changes.
- **Edit Index in Three-Way View…** lets you review HEAD and Working Tree while
  editing an index draft. Apply the reviewed draft to update the index.
- Read discard confirmations carefully. Discard can replace working content
  or delete an untracked file. Inspect the comparison to see the source
  BusyMark will restore.

Files can show Git decorations after repository status is available. A
directory can summarize immediate and nested changes. Use **Add to Git** or
**File History** on eligible files for staging or history.

## Commit

1. Review the staged changes and enter a commit message.
2. Choose **Commit staged**. If Git needs an author name or email, fill in the
   identity form and review the commit again.
3. Check the result before starting another operation. The draft is saved for
   the repository and is retained when a commit fails.

The commit controls offer recent messages, a configured commit template,
signing, **Amend last commit** and **Commit and Push**. The latter creates
the local commit, then opens the push review. Amend replaces the current tip commit.
**Draft with AI** is optional and requires review of the staged patch to be
sent. [AI commit-message drafts](../tools/ai-editing.md#git-commit-message-drafts)

## Branches and other repository operations

Use the branch selector or **Git actions → Branches…** to browse, create or
switch branches. Review the target and any effect on the worktree before
confirming. Additional actions are offered according to repository state
and the selected branch or commit.

| Git actions | Review before applying |
| --- | --- |
| **Fetch…**, **Pull…**, **Push…**, **Manage remotes…** | Check the remote, source and destination refs, upstream and requested update. Push publishes the reviewed commits or tags. |
| **Merge**, **Rebase…**, **Conflicts and current operation…** | Review the target or sequence. If Git stops, compare conflict versions and edit the result. Save it and stage the resolution before continuing. Abort, skip or quit only when offered and after reviewing the consequences. |
| **Stashes…** | Choose the tracked, staged or optional untracked content to stash. Inspect an entry before applying, popping, branching or dropping it. |
| **Worktrees…**, **Submodules…** | Review the named directory, branch or recorded submodule revision before making a change. Removing a worktree with local content requires explicit confirmation. |
| **Reflog and recovery…** | Inspect a recorded revision or create a recovery branch at that entry. |

BusyMark checks affected open documents before Git operations that can replace
or remove files. Resolve any Save, Discard or Cancel prompt before proceeding.
After a file-changing operation BusyMark refreshes affected files. Review any
Git failure or uncertain result before retrying.
