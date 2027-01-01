#!/bin/bash
# scene-repl.sh - keeps the session open and runs every script that do.sh drops into /lab/repl (interactive exploration).
. /repo/visual/lib.sh
mkdir -p /lab/repl; rm -f /lab/repl/*; touch /lab/repl/ready
while :; do
  if [ -f /lab/repl/cmd ]; then mv /lab/repl/cmd /lab/repl/run; grep -q '^#quit' /lab/repl/run && break; ( . /lab/repl/run ) > /lab/repl/out 2>&1; mv /lab/repl/out /lab/repl/done; fi
  sleep 0.2
done
