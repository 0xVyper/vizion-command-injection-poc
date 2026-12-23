# vizion ≤ 2.2.1 — OS command injection via the repository path (CWE-78)

![status](https://img.shields.io/badge/status-public-blue?style=flat-square)
![CWE](https://img.shields.io/badge/CWE-78-555?style=flat-square)
![CVSS 3.1](https://img.shields.io/badge/CVSS%203.1-7.3%20High-d93f0b?style=flat-square)
![npm](https://img.shields.io/badge/npm-vizion%20%E2%89%A4%202.2.1-cb3837?style=flat-square&logo=npm)

> Reported to VulnCheck on 2026-12-17; closed without a CVE on 2026-12-22 (no release or commit in years). Upstream: [keymetrics/vizion#40](https://github.com/keymetrics/vizion/issues/40).

## TL;DR

| | |
|---|---|
| **Package** | [`vizion`](https://www.npmjs.com/package/vizion) — git/hg/svn metadata for a folder (~1.1M weekly downloads, 1,860 dependents; historically used by PM2) |
| **Affected** | all versions ≤ 2.2.1 (latest) |
| **Sink** | every command is built as `cd '<folder>';<cmd>` and run with `child_process.exec` |
| **Trigger** | a repository whose path contains `'` — e.g. `repo'; id > out.txt; echo '` |
| **Reachable via** | `analyze`, `isUpToDate`, `update`, `revertTo`, `prev`, `next` (`{ folder }`) |
| **Fix** | `execFile(cmd, args, { cwd: folder })` — what PM2 7 did in its embedded rewrite |

### Scope (tested, not assumed)

- **PM2 ≤ 6.x** depends on vizion but its automatic git parsing is **disabled by default** (`ENABLE_GIT_PARSING: false`): starting an app in a crafted directory did **not** execute (`poc/poc-pm2.sh`).
- **PM2 ≥ 7.0** replaced vizion with an `execFile`-based rewrite: not affected.
- Real exposure: tools that call vizion directly on directories an attacker can name (deploy dashboards, CI helpers, repository browsers, uploaded/cloned projects).

## Quick start

```sh
./poc/run.sh     # node, npm, git. Installs vizion@2.2.1 into poc/node_modules (no install scripts)
```

Expected: `[+] vizion.analyze executed injected command: uid=...`

## Root cause

```js
// lib/cliCommand.js (UNIX)
function cdToPath(folder) { return "cd '" + folder + "'"; }   // embedded quote not escaped
// commands joined with ";" -> the injected part runs even though `cd` fails
```

An earlier fix added a hex check on `revision` in `revertTo`; `folder` was never covered.

## Files

| File | What it shows |
|---|---|
| `poc/poc-lib.js` | creates a repo with a crafted name and calls `vizion.analyze()` |
| `poc/poc-pm2.sh` | scope check against a real PM2 daemon (isolated `PM2_HOME`) |
| `REPORT.md` | full report sent to VulnCheck, including the PM2 scope note |

## Disclosure timeline

| Date | Event |
|---|---|
| 2026-12-17 | Found, PoC written, reported to VulnCheck (submission `6629d95c-…`) |
| 2026-12-22 | VulnCheck closes without a CVE; issue #40 opened |
| 2026-12-22 | Repository made public |

Run only on machines you own. Author: **Thales Matheus Vasconcelos** ([@0xVyper](https://github.com/0xVyper) · [duality.zip](https://duality.zip)).
