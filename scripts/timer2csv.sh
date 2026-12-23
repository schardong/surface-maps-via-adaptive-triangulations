#!/usr/bin/env bash
# timer2csv.sh - Converts lines "[TIMER] <rótulo> took <value>s." to CSV.
# Outputs a sincle CSV line per run. A new run starts when a line label repeats
#
# usage:
#   ./timer2csv.sh runs_collated.log > times.csv
#   cat run_*.log | ./timer2csv.sh > times.csv

set -euo pipefail

input="${1:-/dev/stdin}"

awk '
BEGIN { r = 1; nl = 0; maxr = 0 }
{ sub(/\r$/, "") }
/^\[TIMER\]/ {
    line = $0
    sub(/^\[TIMER\] /, "", line)
    if (!match(line, / took [-+0-9.eE]+s\.?$/)) next

    label = substr(line, 1, RSTART - 1)
    value = substr(line, RSTART + 6)
    sub(/s\.?$/, "", value)

    # Label already present on this run -> starts new run
    if ((r, label) in v) r++

    if (!(label in seen)) {
        seen[label] = 1
        labels[++nl] = label
    }
    v[r, label] = value
    if (r > maxr) maxr = r
}
END {
    printf "run"
    for (i = 1; i <= nl; i++) printf ",%s (s)", labels[i]
    printf "\n"

    for (r = 1; r <= maxr; r++) {
        printf "%d", r
        for (i = 1; i <= nl; i++) {
            printf ","
            if ((r, labels[i]) in v) printf "%s", v[r, labels[i]]
        }
        printf "\n"
    }
}
' "$input"
