import test from 'node:test';
import assert from 'node:assert/strict';
import { mkdtempSync, rmSync, rmdirSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { createApp } from '../src/app.js';
import { openDatabase, readSchoolData } from '../src/database.js';

async function listen(t, db) {
  const server = createApp(db).listen(0, '127.0.0.1');
  await new Promise((resolve, reject) => {
    server.once('listening', resolve);
    server.once('error', reject);
  });
  t.after(() => new Promise((resolve, reject) =>
    server.close((error) => error ? reject(error) : resolve())));
  return `http://127.0.0.1:${server.address().port}`;
}

test('health and school-data return the Flutter response shape', async (t) => {
  const db = openDatabase(':memory:');
  t.after(() => db.close());
  const base = await listen(t, db);
  const health = await fetch(`${base}/health`);
  assert.equal(health.status, 200);
  assert.deepEqual(await health.json(), { status: 'ok', database: 'connected' });

  const response = await fetch(`${base}/api/school-data`);
  assert.equal(response.status, 200);
  const data = await response.json();
  assert.deepEqual(Object.keys(data), [
    'attendance', 'grades', 'behaviorReports', 'checkInOut', 'announcements', 'schedule',
  ]);
  for (const records of Object.values(data)) assert.equal(records.length, 1);
  assert.equal(data.attendance[0].status, 'present');
  assert.equal(data.grades[0].score, 88);
  assert.equal(data.behaviorReports[0].severity, 'low');
  assert.equal(data.checkInOut[0].checkedIn, true);
  assert.ok(Number.isFinite(Date.parse(data.schedule[0].startDate)));
  const updated = structuredClone(data);
  updated.grades[0].score = 93;
  const saved = await fetch(`${base}/api/school-data`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify(updated),
  });
  assert.equal(saved.status, 200);
  assert.equal((await (await fetch(`${base}/api/school-data`)).json()).grades[0].score, 93);
  const invalid = await fetch(`${base}/api/school-data`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ ...updated, grades: [{ id: 'broken' }] }),
  });
  assert.equal(invalid.status, 400);
  assert.equal((await (await fetch(`${base}/api/school-data`)).json()).grades[0].score, 93);
});

test('empty databases return six empty lists', () => {
  const db = openDatabase(':memory:', { seedDemo: false });
  try {
    for (const records of Object.values(readSchoolData(db))) assert.deepEqual(records, []);
  } finally {
    db.close();
  }
});

test('database persists across restarts without reseeding', () => {
  const directory = mkdtempSync(join(tmpdir(), 'parentlink-test-'));
  const path = join(directory, 'test.sqlite');
  try {
    const first = openDatabase(path);
    first.exec("UPDATE grades SET score = 91 WHERE id = 'g1'");
    first.close();
    const reopened = openDatabase(path);
    try {
      assert.equal(readSchoolData(reopened).grades[0].score, 91);
    } finally {
      reopened.close();
    }
  } finally {
    rmSync(path, { force: true });
    rmdirSync(directory);
  }
});

test('unavailable database returns 503 without internal details', async (t) => {
  const db = openDatabase(':memory:');
  const base = await listen(t, db);
  db.close();
  for (const path of ['/health', '/api/school-data']) {
    const response = await fetch(base + path);
    assert.equal(response.status, 503);
    assert.match((await response.json()).error, /unavailable/i);
  }
});
