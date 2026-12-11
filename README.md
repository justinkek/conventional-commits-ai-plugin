<h1 align="center">conventional-commits-ai-plugin</h1>

<p align="center">commit messages that say what changed and why</p>

## 1. What it is

`rules/conventional-commits.md` states how a commit's subject is written: `<type>(<scope>): <description>`, from [Conventional Commits](https://www.conventionalcommits.org/).

`hooks/guard-commit-messages.sh` denies a `git commit -m` whose subject breaks it, naming what is wrong.

## 2. How it works

| File | When it runs | What it does |
| --- | --- | --- |
| `rules/conventional-commits.md` | session start | states the convention |
| `hooks/guard-commit-messages.sh` | before a `git commit` | denies a subject outside it |

It checks the type, the ceiling on the subject's length, a capital letter opening the description, and a full stop ending it. A commit that opens an editor writes its message where no hook can see it, so nothing is checked there.

`SUBJECT_CEILING` moves the ceiling, 72 by default. `EXTRA_TYPES` adds a project's own.

## 3. Install

<!-- ai-plugin-sdk install -->

Copy/paste into your CLI prompt:

```text
Install the conventional-commits-ai-plugin plugin from https://github.com/justinkek/conventional-commits-ai-plugin, refer to the repo's INSTALL.md for instructions.
```

Or 🔗 [check the installation instructions](INSTALL.md).

See 🔗 [product compatibility](COMPATIBILITY.md) for what installation,
hooks and reloads support on each product and surface.

<!-- ai-plugin-sdk install end -->

## 4. Tests

    tests/run-tests

The plugin's own behaviour is above. The SDK's suite runs against it too:

    ../ai-plugin-sdk/tests/run-tests "$PWD"
