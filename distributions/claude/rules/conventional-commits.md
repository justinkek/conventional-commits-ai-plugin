# Commit messages

A commit's subject is `<type>(<scope>): <description>`, the scope optional.

| Type | For |
| --- | --- |
| `feat` | a feature |
| `fix` | a defect |
| `perf` | a change that makes it faster |
| `refactor` | a change that alters no behaviour |
| `style` | formatting alone |
| `chore` | dependencies, configuration, housekeeping |
| `docs` | documentation |
| `test` | tests |
| `build` | the build or its dependencies |
| `ci` | the pipeline |
| `revert` | undoing an earlier commit |

Write the description in the imperative - "add the login page", not "added" or
"adds" - in lowercase, with no full stop at the end. Keep the subject under
{ceiling} characters. A breaking change carries `!` before the colon, as
`feat(api)!: drop the v1 endpoint`.

The body, after a blank line, says why the change was needed and what it does,
in plain sentences.
