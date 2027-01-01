#!/bin/bash
# do.sh - HOST side: run shell code (stdin) in the session kept open by scene-repl.sh and print its output. "echo '#quit' | do.sh" ends it.
S=${RIG_SHARE:-$LAB/share}/repl
for i in $(seq 300); do [ -f $S/ready ] && break; sleep 0.2; done; [ -f $S/ready ] || { echo "no session"; exit 1; }
rm -f $S/done; cat > $S/cmd.t; grep -q '^#quit' $S/cmd.t && Q=1; chmod 644 $S/cmd.t; mv $S/cmd.t $S/cmd; [ "${Q:-}" ] && { rm -f $S/ready; exit 0; }
for i in $(seq ${1:-900}); do [ -f $S/done ] && { cat $S/done; exit 0; }; sleep 0.1; done; echo "timeout"
