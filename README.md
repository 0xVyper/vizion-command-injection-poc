# vizion <= 2.2.1 — OS command injection via `folder` (CWE-78)

**Embargoed:** reported to VulnCheck for coordinated disclosure on 2026-12-17. Keep private until the CVE is published.

Every git/hg/svn command is built as `cd '<folder>';<cmd>` and run with `child_process.exec`. A single quote in a repository's path breaks out of the quotes and the rest of the directory name runs as shell commands. Reachable through `analyze`, `isUpToDate`, `update`, `revertTo`, `prev` and `next`.

## Run

```bash
./poc/run.sh      # needs node, npm, git; installs vizion@2.2.1 locally
```

Expected output: `[+] vizion.analyze executed injected command: uid=...`

| file | what it shows |
|---|---|
| `poc/poc-lib.js` | creates a repo named `repo'; id > vizion-pwned.txt; echo '` and calls `vizion.analyze()` |
| `poc/poc-pm2.sh` | scope check against pm2: **pm2 6.x does not reach the sink by default** (`ENABLE_GIT_PARSING: false`); pm2 7.x uses an `execFile` rewrite |
| `REPORT.md` | full write-up: root cause, scope, CVSS (~7.3), fix |

Run only on your own machine. Author: Thales Matheus Vasconcelos ([@0xVyper](https://github.com/0xVyper)).
