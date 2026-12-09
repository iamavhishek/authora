# release_changes

Lists every commit since the last release, with git SHAs, so a human or an agent can read the changes and write a changelog.

The tool is read-only. It runs `git log` and `git show` and never changes the repository.

## Usage

Run from the repository root:

```
dart run tool/release_changes.dart [--since REF] [--format md|json] [--out FILE]
```

| Option | Meaning |
| --- | --- |
| `--since REF` | Baseline tag, branch or SHA. Default: the latest `v*` tag reachable from `HEAD`. |
| `--format md\|json` | `md` (default) is for people. `json` is for agents and scripts. |
| `--out FILE` | Write the result to a file instead of stdout. |

Exit codes: `0` ok, `1` no `v*` tag found and no `--since` given, `2` a git command failed, `64` bad arguments.

## Release workflow

1. Tag every release at the commit you ship, using the `v<version>` form:

   ```
   git tag -a v1.0.1 -m "Authora 1.0.1" <sha>
   git push origin v1.0.1
   ```

2. Work normally. Use conventional commit prefixes (`feat:`, `fix:`, `refactor:`, ...) so commits group correctly.
3. Before the next release, commit everything, then generate the change list:

   ```
   dart run tool/release_changes.dart --out changes.md
   ```

4. Give `changes.md` (or `--format json`) to a person or agent to write the changelog. Use `git show <sha>` to read the real diff of any commit.
5. Bump the version in `pubspec.yaml`, tag the new release, and repeat.

## Output

### Markdown

- Header: the range `base..head`, the commit count, and the `pubspec.yaml` version change.
- Commits grouped by type: Features, Fixes, Performance, Refactors, Docs, Tests, Build, CI, Chores, Style. Commits without a recognised prefix go under "Other (unprefixed)".
- Each commit line: short SHA, scope, title, `(+added/-removed, N files, date)`, and a `BREAKING` flag. The commit body appears as a quote.
- "Most-touched files": the 10 files changed by the most commits. Use it to spot themes.

### JSON

```json
{
  "base": "v1.0.1",
  "base_version": "1.0.1+4",
  "head": "abc1234",
  "head_version": "1.0.2+5",
  "commits": [
    {
      "sha": "<full sha>",
      "short_sha": "abc1234",
      "date": "2026-12-09",
      "author": "Name",
      "type": "feat",
      "scope": "settings",
      "breaking": false,
      "subject": "feat(settings): add x",
      "body": "...",
      "insertions": 10,
      "deletions": 2,
      "files": [{ "path": "lib/x.dart", "added": 10, "removed": 2 }]
    }
  ]
}
```

`scope` and `body` appear only when the commit has them. Binary files report `0` added and removed lines.

## Notes

- Only committed work is included. Uncommitted changes do not appear.
- Merge commits are skipped (`--no-merges`).
- A commit is `BREAKING` when its prefix ends in `!` (for example `feat!:`) or its body contains `BREAKING CHANGE`.
- The commit list is raw material. Release notes should describe user-visible changes, so skip internal refactors, chores and docs unless users would notice them.
- Also update `fastlane/metadata/android/en-US/changelogs/<versionCode>.txt` for each Play release.
