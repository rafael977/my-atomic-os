#!/usr/bin/env bash
set -euo pipefail

# The upstream Terra bootstrap is unsigned; subsequent RPMs use Terra's key.
if ! rpm -q terra-release >/dev/null 2>&1; then
    dnf install -y --nogpgcheck --repofrompath 'terra,https://repos.fyralabs.com/terra$releasever' terra-release
fi
