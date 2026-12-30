import test from 'node:test';
import assert from 'node:assert/strict';
import { createApp } from '../src/app.js';
import {
  AiSummaryError,
  createGeminiSummaryService,
  parseTermSummaryInput,
} from '../src/ai_summary.js';
import { openDatabase } from '../src/database.js';

async function listen(t, db, options) {
  const server = createApp(db, options).listen(0, '127.0.0.1');
  await new Promise((resolve, reject) => {
    server.once('listening', resolve);
    server.once('error', reject);
  });
  t.after(() => new Promise((resolve, reject) =>
    server.close((error) => error ? reject(error) : resolve())));
  return `http://127.0.0.1:${server.address().port}`;
}

const validBody = {
  term: 'Term 1',
  attendance: { present: 8, late: 1, absent: 0 },
  grades: [{ subject: 'Mathematics', score: 88 }],
  behavior: [{ description: 'Helped a classmate.', severity: 'low' }],
};

test('term-summary returns the AI text from the server-side service', async (t) => {
  const db = openDatabase(':memory:');
  t.after(() => db.close());
  let received;
  const base = await listen(t, db, {
    aiSummaryService: {
      configured: true,
      async summarize(input) {
        received = input;
        return 'A short summary written by the fake AI.';
      },
    },
  });
  const response = await fetch(`${base}/api/term-summary`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify(validBody),
  });
  assert.equal(response.status, 200);
  assert.deepEqual(await response.json(), {
    summary: 'A short summary written by the fake AI.',
  });
  assert.deepEqual(received, validBody);
});

test('term-summary rejects names, IDs and invalid input with 400', async (t) => {
  const db = openDatabase(':memory:');
  t.after(() => db.close());
  const base = await listen(t, db, {
    aiSummaryService: {
      configured: true,
      async summarize() {
        throw new Error('must not be called');
      },
    },
  });
  const badBodies = [
    { ...validBody, studentId: 's-101' },
    { ...validBody, studentName: 'Mimi Bekele' },
    { ...validBody, attendance: { present: -1, late: 0, absent: 0 } },
    { ...validBody, grades: [{ subject: 'Math', score: 101 }] },
    { ...validBody, behavior: [{ description: 'x', severity: 'bad' }] },
  ];
  for (const body of badBodies) {
    const response = await fetch(`${base}/api/term-summary`, {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify(body),
    });
    assert.equal(response.status, 400);
  }
});

test('term-summary maps refused, slow, wrong and unavailable answers', async (t) => {
  const db = openDatabase(':memory:');
  t.after(() => db.close());
  const cases = [
    [new AiSummaryError('refused', 'Refused.', 422), 422, 'refused'],
    [new AiSummaryError('slow', 'Slow.', 504), 504, 'slow'],
    [new AiSummaryError('invalid', 'Wrong.', 502), 502, 'invalid'],
    [new AiSummaryError('unavailable', 'Down.', 503), 503, 'unavailable'],
  ];
  for (const [error, status, code] of cases) {
    const base = await listen(t, db, {
      aiSummaryService: {
        configured: true,
        async summarize() {
          throw error;
        },
      },
    });
    const response = await fetch(`${base}/api/term-summary`, {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify(validBody),
    });
    assert.equal(response.status, status);
    assert.equal((await response.json()).code, code);
  }
});

test('term-summary reports a server without an AI key as unavailable', async (t) => {
  const db = openDatabase(':memory:');
  t.after(() => db.close());
  const base = await listen(t, db, {
    aiSummaryService: createGeminiSummaryService({ apiKey: '' }),
  });
  const response = await fetch(`${base}/api/term-summary`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify(validBody),
  });
  assert.equal(response.status, 503);
  const body = await response.json();
  assert.equal(body.code, 'unavailable');
  assert.doesNotMatch(JSON.stringify(body), /GEMINI_API_KEY|AI_API_KEY/);
});

test('parseTermSummaryInput accepts only anonymous fields', () => {
  assert.deepEqual(parseTermSummaryInput(validBody), validBody);
  assert.throws(() => parseTermSummaryInput({ ...validBody, name: 'x' }), TypeError);
});

test('Gemini service calls the provider on the server and returns text', async () => {
  const calls = [];
  const service = createGeminiSummaryService({
    apiKey: 'server-secret-key',
    model: 'test-model',
    fetchImpl: async (url, options) => {
      calls.push({ url, options });
      return {
        ok: true,
        async json() {
          return {
            candidates: [
              { finishReason: 'STOP', content: { parts: [{ text: '  A valid AI summary.  ' }] } },
            ],
          };
        },
      };
    },
  });
  assert.equal(service.configured, true);
  const summary = await service.summarize(parseTermSummaryInput(validBody));
  assert.equal(summary, 'A valid AI summary.');
  assert.equal(calls.length, 1);
  assert.match(calls[0].url, /test-model:generateContent\?key=server-secret-key/);
  const requestBody = JSON.parse(calls[0].options.body);
  assert.equal(requestBody.generationConfig.maxOutputTokens, 2000);
  assert.doesNotMatch(JSON.stringify(requestBody), /Mimi|s-101/);
});

test('Gemini service handles refusal, wrong answers, timeout and missing key', async () => {
  const input = parseTermSummaryInput(validBody);

  const noKey = createGeminiSummaryService({ apiKey: '' });
  await assert.rejects(
    () => noKey.summarize(input),
    (error) => error instanceof AiSummaryError && error.code === 'unavailable',
  );

  const refused = createGeminiSummaryService({
    apiKey: 'k',
    fetchImpl: async () => ({
      ok: true,
      async json() {
        return { promptFeedback: { blockReason: 'SAFETY' }, candidates: [] };
      },
    }),
  });
  await assert.rejects(
    () => refused.summarize(input),
    (error) => error instanceof AiSummaryError && error.code === 'refused',
  );

  const empty = createGeminiSummaryService({
    apiKey: 'k',
    fetchImpl: async () => ({
      ok: true,
      async json() {
        return { candidates: [{ finishReason: 'STOP', content: { parts: [] } }] };
      },
    }),
  });
  await assert.rejects(
    () => empty.summarize(input),
    (error) => error instanceof AiSummaryError && error.code === 'invalid',
  );

  const slow = createGeminiSummaryService({
    apiKey: 'k',
    timeoutMs: 20,
    fetchImpl: (_url, { signal }) => new Promise((_resolve, reject) => {
      signal.addEventListener('abort', () => {
        const error = new Error('aborted');
        error.name = 'TimeoutError';
        reject(error);
      });
    }),
  });
  await assert.rejects(
    () => slow.summarize(input),
    (error) => error instanceof AiSummaryError && error.code === 'slow',
  );
});
