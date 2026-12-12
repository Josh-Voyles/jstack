#!/usr/bin/env bash
# Append a well-formed row to a paper-trail decision log (TSV).
# Usage: log.sh <logfile> <phase> <decision> <why> <evidence> <result>
set -euo pipefail

if [[ "$#" -ne 6 ]]; then
	printf 'usage: log.sh <logfile> <phase> <decision> <why> <evidence> <result>\n' >&2
	exit 1
fi

logfile="$1"
shift

logdir="$(dirname "$logfile")"
if [[ -n "$logdir" && "$logdir" != "." && ! -d "$logdir" ]]; then
	mkdir -p "$logdir"
fi

ts="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
# Strip tabs and line breaks so cells stay on one line, default empty/whitespace-only
# cells to "-", and prefix any cell whose first non-whitespace char a spreadsheet
# would parse as a formula (=, +, -, @) with a single quote. The skill expects
# this log to be read in spreadsheets, so attacker-controlled evidence (PR
# titles, filenames, generated text) must not become formula execution when a
# reviewer opens the file.
clean() {
	local v trimmed
	v=$(printf '%s' "$1" | tr '\t\n\r' '   ')
	trimmed="${v#"${v%%[![:space:]]*}"}"
	if [[ -z "$trimmed" ]]; then
		printf '%s' '-'
		return
	fi
	case "$trimmed" in
		=*|+*|-*|@*) printf "'%s" "$v" ;;
		*) printf '%s' "$v" ;;
	esac
}

c1="$(clean "$1")"
c2="$(clean "$2")"
c3="$(clean "$3")"
c4="$(clean "$4")"
c5="$(clean "$5")"

lockdir="${logfile}.lock"
attempts=0
while ! mkdir "$lockdir" 2>/dev/null; do
	attempts=$((attempts + 1))
	if [[ "$attempts" -ge 200 ]]; then
		printf 'error: timed out waiting for lock: %s\n' "$lockdir" >&2
		exit 1
	fi
	sleep 0.05
done
trap 'rmdir "$lockdir" 2>/dev/null || true' EXIT

if [[ -s "$logfile" ]]; then
	# read succeeds only if the last byte is a newline.
	if ! tail -c 1 < "$logfile" | IFS= read -r; then
		printf 'error: log has no final newline: %s\n' "$logfile" >&2
		exit 1
	fi
else
	# Append even if the size test was wrong (e.g. on a network mount).
	printf 'ts\tphase\tdecision\twhy\tevidence\tresult\n' >> "$logfile"
fi

printf '%s\t%s\t%s\t%s\t%s\t%s\n' \
	"$ts" "$c1" "$c2" "$c3" "$c4" "$c5" \
	>> "$logfile"
