#!/usr/bin/env bash
set -euo pipefail

# Fail the image build instead of shipping a kernel without its NVIDIA module.
mapfile -t kernels < <(find /usr/lib/modules -mindepth 1 -maxdepth 1 -type d -printf '%f\n')
if [ "${#kernels[@]}" -ne 1 ]; then
    echo "Expected exactly one kernel in the image; found ${#kernels[@]}" >&2
    exit 1
fi
for module in nvidia nvidia_modeset nvidia_drm; do
    modinfo -k "${kernels[0]}" "$module" >/dev/null
done
command -v nvidia-smi >/dev/null
