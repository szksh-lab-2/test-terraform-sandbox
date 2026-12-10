#!/usr/bin/env bash
# Run a command under landrun with a minimal allow list.
# Usage: sbx.sh <tf dir (absolute)> [extra landrun args...] -- <command...>
set -euo pipefail
tf_dir=$1
shift
extra=()
while [ "$#" -gt 0 ] && [ "$1" != "--" ]; do
  extra+=("$1")
  shift
done
shift
: "${SBX_TMP:?}" "${TF_BIN_DIR:?}" "${LANDRUN:?}"
mkdir -p "$SBX_TMP/home" "$SBX_TMP/tmp" "$SBX_TMP/plugin-cache" "$tf_dir/.terraform"
ro_etc=()
for p in /etc/ssl /etc/ca-certificates /etc/resolv.conf /etc/hosts /etc/nsswitch.conf /etc/gai.conf; do
  [ -e "$p" ] && ro_etc+=(--ro "$p")
done
rox_sys=()
for p in /usr /bin /lib /lib64; do
  [ -e "$p" ] && rox_sys+=(--rox "$p")
done
sbx_path=${SBX_PATH:-$TF_BIN_DIR:/usr/local/bin:/usr/bin:/bin}
set -x
PATH=$sbx_path exec "$LANDRUN" --log-level "${LANDRUN_LOG_LEVEL:-info}" \
  "${rox_sys[@]}" "${ro_etc[@]}" \
  --rox "$TF_BIN_DIR" \
  --ro "$tf_dir" \
  --rwx "$tf_dir/.terraform" \
  --rwx "$SBX_TMP" \
  --unrestricted-network \
  --env "HOME=$SBX_TMP/home" --env "TMPDIR=$SBX_TMP/tmp" --env "PATH=$sbx_path" \
  --env "TF_PLUGIN_CACHE_DIR=$SBX_TMP/plugin-cache" --env CHECKPOINT_DISABLE=1 --env TF_IN_AUTOMATION=1 \
  "${extra[@]}" -- "$@"
