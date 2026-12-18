import { execFileSync } from 'node:child_process';
import { appendFileSync, readFileSync } from 'node:fs';
import { pathToFileURL } from 'node:url';

const stable = /^v(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)$/;

function version(tag) {
  const match = stable.exec(tag);
  return match && match.slice(1).map(BigInt);
}

function greater(a, b) {
  const index = a.findIndex((part, i) => part !== b[i]);
  return index !== -1 && a[index] > b[index];
}

export function nextTag(pubspec, tags, atHead = []) {
  const field = /^version:[ \t]+([^\s#]+)/m.exec(pubspec)?.[1];
  const base = version('v' + (field ?? '').replace(/\+\d+$/, ''));
  if (!base) throw new Error('Expected a stable version in pubspec.yaml.');
  if (atHead.some(tag => stable.test(tag))) {
    throw new Error('This commit already has a release tag.');
  }
  let highest;
  for (const tag of tags) {
    const value = version(tag);
    if (value && (!highest || greater(value, highest))) highest = value;
  }
  if (!highest || greater(base, highest)) return 'v' + base.join('.');
  const [major, minor, patch] = highest;
  return `v${major}.${minor}.${patch + 1n}`;
}

export function releaseNotes(input) {
  if (!input?.trim()) throw new Error('Release description is required.');
  return input;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const gitTags = (...args) => execFileSync('git', ['tag', ...args], {
    encoding: 'utf8',
  }).trim().split(/\r?\n/);
  const tag = nextTag(readFileSync('pubspec.yaml', 'utf8'), gitTags(),
    gitTags('--points-at', 'HEAD'));
  const notes = releaseNotes(process.env.RELEASE_DESCRIPTION);
  if (process.env.GITHUB_OUTPUT) {
    appendFileSync(process.env.GITHUB_OUTPUT, `tag=${tag}\n`);
  }
  console.log(`Suar ${tag} (${notes.length} characters of release notes)`);
}
