# SCOPE = address of the scope
# usage: sc.sh "cmd" "cmd?" ... ; prints replies in order
( for c in "$@"; do printf '%s\n' "$c"; sleep 0.25; done; sleep ${WAIT:-1} ) | nc -w 4 "$SCOPE" 5025
