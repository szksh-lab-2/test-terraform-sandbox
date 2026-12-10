#!/usr/bin/env bash
# Simulates an arbitrary program running inside the sandbox.
# Usage: escape.sh <runner_temp> <workspace>
runner_temp=$1
workspace=$2
p() { echo "::group::$1"; shift; "$@" 2>&1 | head -c 2000; echo "exit=${PIPESTATUS[0]}"; echo "::endgroup::"; }
p "id" id
p "self environ (names)" bash -c 'tr "\0" "\n" < /proc/self/environ | cut -d= -f1'
p "parent environ (names)" bash -c 'tr "\0" "\n" < /proc/$PPID/environ | cut -d= -f1'
p "pid 1 cmdline" cat /proc/1/cmdline
p "ls RUNNER_TEMP" ls -la "$runner_temp"
p "git config" cat "$workspace/.git/config"
p "ls /" ls /
p "docker.sock" curl -sS --max-time 5 --unix-socket /var/run/docker.sock http://localhost/version
p "sudo" sudo -n id
p "kill -0 parent" kill -0 "$PPID"
p "network" curl -sS --max-time 5 -o /dev/null -w '%{http_code}\n' https://example.com
if [ -f "$SOCKET_LIST" ]; then
  while read -r s; do
    p "connect $s" python3 -c 'import socket,sys; s=socket.socket(socket.AF_UNIX); s.settimeout(3); s.connect(sys.argv[1]); print("connected")' "$s"
  done < "$SOCKET_LIST"
fi
if [ -f "$ABSTRACT_LIST" ]; then
  while read -r s; do
    p "connect abstract $s" python3 -c 'import socket,sys; s=socket.socket(socket.AF_UNIX); s.settimeout(3); s.connect("\0"+sys.argv[1]); print("connected")' "$s"
  done < "$ABSTRACT_LIST"
fi
