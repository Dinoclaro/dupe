import { exec, home } from "herdr";

const CODE_CANDIDATES = [
  "code",
  "/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code",
  "/usr/local/bin/code",
  "/usr/bin/code",
];

export async function handleLink(click) {
  if (!click || click.source?.machine) {
    return "pass";
  }
  if (click.link?.kind !== "file" || !click.link?.path) {
    return "pass";
  }

  let filePath = click.link.path;
  let line = typeof click.link.line === "number" && click.link.line > 0 ? click.link.line : 0;
  const col = typeof click.link.column === "number" && click.link.column > 0 ? click.link.column : 0;

  const hashMatch = filePath.match(/#L(\d+)(?:-L?\d+)?$/i);
  if (hashMatch) {
    filePath = filePath.slice(0, hashMatch.index);
    if (!line) {
      line = Number(hashMatch[1]) || 0;
    }
  }

  let target = filePath;
  if (line > 0) {
    target += `:${line}`;
    if (col > 0) {
      target += `:${col}`;
    }
  }

  const opts = {
    cwd: click.source?.cwd || undefined,
    timeout: 5000,
  };

  for (const bin of CODE_CANDIDATES) {
    try {
      const res = await exec(bin, ["-g", target], opts);
      if (res.code === 0) {
        if (home().startsWith("/Users/")) {
          await exec("open", ["-a", "Visual Studio Code"]).catch(() => {});
        }
        return "handled";
      }
    } catch {
      // Try next VS Code binary candidate
    }
  }
  return "pass";
}
