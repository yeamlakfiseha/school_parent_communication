const express = require('express');
const fs = require('node:fs/promises');
const path = require('node:path');

const app = express();
const port = Number(process.env.PORT || 3000);
const dataFile = path.join(__dirname, 'data', 'school-data.json');
const collections = [
  'attendance',
  'grades',
  'behaviorReports',
  'checkInOut',
  'announcements',
  'schedule',
];

app.use(express.json({ limit: '1mb' }));

function normalizeData(value) {
  const source = value && typeof value.data === 'object' ? value.data : value;
  return Object.fromEntries(
    collections.map((name) => [name, Array.isArray(source?.[name]) ? source[name] : []]),
  );
}

async function readSchoolData() {
  return normalizeData(JSON.parse(await fs.readFile(dataFile, 'utf8')));
}

async function writeSchoolData(value) {
  const normalized = normalizeData(value);
  const temporaryFile = `${dataFile}.tmp`;
  await fs.writeFile(temporaryFile, `${JSON.stringify(normalized, null, 2)}\n`);
  await fs.rename(temporaryFile, dataFile);
  return normalized;
}

app.get('/health', (_request, response) => {
  response.json({ status: 'ok' });
});

app.get('/api/school-data', async (_request, response, next) => {
  try {
    response.json(await readSchoolData());
  } catch (error) {
    next(error);
  }
});

app.post('/api/school-data', async (request, response, next) => {
  try {
    const saved = await writeSchoolData(request.body);
    response.status(200).json(saved);
  } catch (error) {
    next(error);
  }
});

app.use((error, _request, response, _next) => {
  console.error(error);
  response.status(500).json({ error: 'Unable to read or save school data.' });
});

app.listen(port, () => {
  console.log(`ParentLink school API listening on http://127.0.0.1:${port}`);
});
