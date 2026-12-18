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

export function planRelease(pubspec, tags, { bump = 'patch', pushedTag, atHead = [] } = {}) {
  if (!pushedTag && atHead.some(tag => stable.test(tag))) {
    throw new Error('This commit already has a release tag.');
  }
  const field = /^version:[ \t]+([^\s#]+)\+(\d+)[ \t]*(?:#.*)?\r?$/m.exec(pubspec);
  const base = version('v' + field?.[1]);
  if (!base) throw new Error('Expected a stable version with build number in pubspec.yaml.');
  const current = 'v' + field[1];
  let build = BigInt(field[2]);
  let highest = base;
  let published = false;
  for (const tag of tags) {
    const value = version(tag);
    if (!value || tag === pushedTag) continue;
    if (greater(value, highest)) highest = value;
    // Manual releases can advance tags without editing pubspec.yaml.
    if (greater(value, base)) build++;
    if (tag === current || greater(value, base)) published = true;
  }

  let tag = current;
  if (pushedTag) {
    if (pushedTag !== current || published) {
      throw new Error('Release tag must match pubspec.yaml and exceed previous stable tags.');
    }
  } else if (published || bump !== 'patch') {
    const [major, minor, patch] = highest;
    switch (bump) {
      case 'major': tag = `v${major + 1n}.0.0`; break;
      case 'minor': tag = `v${major}.${minor + 1n}.0`; break;
      case 'patch': tag = `v${major}.${minor}.${patch + 1n}`; break;
      default: throw new Error('Expected major, minor or patch.');
    }
    build++;
  }
  if (build < 1n || build > 2100000000n) throw new Error('Invalid Android build number.');
  return { tag, build: String(build) };
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const gitTags = (...args) => execFileSync('git', ['tag', ...args], {
    encoding: 'utf8',
  }).trim().split(/\r?\n/);
  const pubspec = readFileSync('pubspec.yaml', 'utf8');
  const tags = gitTags();
  if (process.argv[2] === '--plan') {
    console.log(JSON.stringify(planRelease(pubspec, tags, { bump: process.argv[3] })));
  } else {
    const pushedTag = process.env.RELEASE_TAG;
    const { tag, build } = planRelease(pubspec, tags, {
      pushedTag, atHead: gitTags('--points-at', 'HEAD'),
    });
    if (process.env.GITHUB_OUTPUT) {
      appendFileSync(process.env.GITHUB_OUTPUT, `tag=${tag}\nbuild=${build}\n`);
    }
    console.log(`Suar ${tag} (build ${build})`);
  }
}
