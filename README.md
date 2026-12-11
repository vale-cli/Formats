# Formats [![Build + Test](https://github.com/vale-cli/Formats/actions/workflows/main.yml/badge.svg)](https://github.com/vale-cli/Formats/actions/workflows/main.yml) ![Vale version](https://img.shields.io/badge/vale-%3E%3D%20v3.0.0-blue.svg) ![license](https://img.shields.io/github/license/mashape/apistatus.svg)

Output formats for [Vale](https://github.com/vale-cli/vale), as a package of [templates](https://vale.sh/docs/topics/templates): the reports that GitHub, GitLab, reviewdog, and other build services read.

## Getting Started

Add the package to your configuration file and run `vale sync`:

```ini
StylesPath = styles

Packages = Formats
```

Then name a format with `--output`:

```sh
vale --output=sarif.tmpl docs/ > vale.sarif
```

## Formats

| Name | Writes | Read by |
| ---- | ------ | ------- |
| `github.tmpl` | An annotation per alert, as a workflow command. | GitHub Actions, which shows each on its line of the pull request. |
| `gitlab.tmpl` | A Code Quality report. | GitLab, as a job's `codequality` report. |
| `junit.tmpl` | JUnit XML, with a suite per file. | Jenkins, CircleCI, Azure Pipelines, and most other runners. |
| `rdjsonl.tmpl` | A diagnostic per line. | [reviewdog](https://github.com/reviewdog/reviewdog), with `-f=rdjsonl`. |
| `sarif.tmpl` | SARIF 2.1.0. | GitHub code scanning and other tools that keep a history of findings. |
| `jsonl.tmpl` | A JSON object per alert, one to a line. | `jq`, scripts, and agents that read alerts one at a time. |
| `summary.tmpl` | A Markdown table per file, then the totals. | A job summary or a pull request comment. |

Each escapes a message for the format it writes, so a quote or an angle bracket in one leaves the report valid.

A suggestion is a notice in `github.tmpl`, `info` in `gitlab.tmpl`, and a test that passes in `junit.tmpl`.

## Changing a format

`vale sync` copies the templates to `config/templates` on the `StylesPath`. To change one, copy it there under another name and pass that name to `--output`: a file named after one of the package's is replaced by the next sync.

## Testing

`./test.sh` installs the package into `test/` with `vale sync`, renders every format, and checks that each report parses.
