import test from 'node:test';
import assert from 'node:assert/strict';
import { planRelease } from './release.mjs';

const nextTag = (spec, tags, atHead) => planRelease(spec, tags, { atHead }).tag;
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

test('increments version and Android build for each release type', () => {
  for (const [bump, tag] of [['major', 'v2.0.0'], ['minor', 'v1.1.0'], ['patch', 'v1.0.1']]) {
    assert.deepEqual(planRelease(spec, ['v1.0.0'], { bump }), { tag, build: '2' });
  }
  assert.deepEqual(planRelease(spec, ['v1.0.0', 'v1.0.1']), { tag: 'v1.0.2', build: '3' });
  assert.throws(() => planRelease('version: 1.0.0+2100000000', ['v1.0.0']), /build number/);
});

test('a pushed tag is verified instead of incremented again', () => {
  const pushedTag = 'v1.0.1';
  const updated = 'version: 1.0.1+2 # Android\r\n';
  const tags = ['v1.0.0', pushedTag];
  assert.deepEqual(planRelease(updated, tags, { pushedTag, atHead: [pushedTag] }),
    { tag: pushedTag, build: '2' });
  assert.throws(() => planRelease(spec, tags, { pushedTag }), /must match/);
  assert.throws(() => planRelease(updated, [...tags, 'v2.0.0'], { pushedTag }), /must match/);
});
