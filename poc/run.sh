#!/usr/bin/env bash
set -u; cd "$(dirname "$0")"
[ -d node_modules/vizion ] || npm i --ignore-scripts --no-audit --no-fund vizion@2.2.1 >/dev/null
node poc-lib.js
