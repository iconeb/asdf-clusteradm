#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/.."

shellcheck --shell=bash --external-sources --source-path=SCRIPTDIR \
  bin/* \
  lib/*.bash \
  scripts/lint.bash

shfmt --language-dialect bash --indent 2 --diff \
  bin/* \
  lib/*.bash \
  scripts/lint.bash
