# asdf-clusteradm

[clusteradm](https://github.com/open-cluster-management-io/clusteradm) plugin for the [asdf version manager](https://asdf-vm.com).

[clusteradm](https://github.com/open-cluster-management-io/clusteradm) is the command-line tool for [Open Cluster Management (OCM)](https://open-cluster-management.io/), a CNCF incubating project for multi-cluster Kubernetes management. It bootstraps the OCM hub control plane (`clusteradm init`), registers managed clusters (`clusteradm join`), and manages add-ons, cluster sets, placements, and more.

## Contents

- [Requirements](#requirements)
- [Install](#install)
- [Use](#use)
- [Supported platforms](#supported-platforms)
- [Configuration](#configuration)
- [Development](#development)

## Requirements

- `bash`, `curl`, `git`, `tar`

## Install

Install the plugin:

```shell
asdf plugin add clusteradm https://github.com/fnebiolo/asdf-clusteradm.git
```

Install clusteradm:

```shell
# Show all installable versions
asdf list-all clusteradm

# Install the latest version
asdf install clusteradm latest

# Install a specific version
asdf install clusteradm 1.4.0
```

Set a version globally (in `~/.tool-versions`) or locally (in `.tool-versions` in a project directory):

```shell
asdf set --home clusteradm latest # asdf >= 0.16
asdf global clusteradm latest     # asdf < 0.16
```

Check that the installation worked:

```shell
clusteradm version
```

## Supported platforms

Prebuilt binaries are downloaded from the [clusteradm releases](https://github.com/open-cluster-management-io/clusteradm/releases):

| OS    | Architectures                |
| ----- | ---------------------------- |
| Linux | amd64, arm64, ppc64le, s390x |
| macOS | amd64, arm64                 |

## Configuration

| Variable           | Purpose                                                                                  |
| ------------------ | ---------------------------------------------------------------------------------------- |
| `GITHUB_API_TOKEN` | Optional. Sent as `Authorization: token <token>` on downloads to avoid GitHub rate limits. |

## Development

Lint the shell scripts (requires [shellcheck](https://github.com/koalaman/shellcheck) and [shfmt](https://github.com/mvdan/sh); versions are pinned in [.tool-versions](.tool-versions)):

```shell
scripts/lint.bash
```

CI runs the lint script, [actionlint](https://github.com/rhysd/actionlint), and a cross-platform plugin smoke test with [asdf-vm/actions/plugin-test](https://github.com/asdf-vm/actions).

## License

[MIT](LICENSE). This plugin is not affiliated with or endorsed by the Open Cluster Management project.
