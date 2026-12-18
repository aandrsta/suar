import test from 'node:test';
import assert from 'node:assert/strict';
import { nextTag, releaseNotes } from './release.mjs';

const spec = 'name: suar\nversion: 1.0.0+1\n';

test('first release uses pubspec without the Android build number', () => {
  assert.equal(nextTag(spec, []), 'v1.0.0');
});

test('increments the largest numeric stable tag, ignoring unrelated tags', () => {
  assert.equal(nextTag(spec, ['v1.0.10', 'v1.0.9', 'v2.0.0-rc.1', 'test']), 'v1.0.11');
  assert.equal(nextTag(spec, ['v2.3.9', 'v1.99.30']), 'v2.3.10');
});

test('a higher explicit app version wins', () => {
  assert.equal(nextTag('version: 1.2.0+8', ['v1.1.4']), 'v1.2.0');
});

test('refuses malformed versions and repeated releases of one commit', () => {
  assert.throws(() => nextTag('version: beta', []), /stable version/);
  assert.throws(() => nextTag(spec, ['v1.0.0'], ['v1.0.0']), /already/);
});

test('requires notes and keeps Markdown and shell characters literal', () => {
  assert.throws(() => releaseNotes('  \n'), /required/);
  const notes = '## Suar\n- **Bash** `$PATH` $(echo hello)\n- Nila 🌊';
  assert.equal(releaseNotes(notes), notes);
});
