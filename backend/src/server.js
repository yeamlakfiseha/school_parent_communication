import { fileURLToPath } from 'node:url';
import { resolve } from 'node:path';
import { createApp } from './app.js';
import { openDatabase } from './database.js';

const port = Number(process.env.PORT ?? 3000);
if (!Number.isInteger(port) || port < 1 || port > 65535) {
  throw new Error('PORT must be an integer between 1 and 65535');
}
const host = process.env.HOST ?? '127.0.0.1';
const defaultPath = fileURLToPath(new URL('../data/school.sqlite', import.meta.url));
const path = process.env.SCHOOL_DB_PATH === ':memory:'
  ? ':memory:'
  : resolve(process.env.SCHOOL_DB_PATH ?? defaultPath);
const seedDemo = process.env.SEED_DEMO_DATA !== 'false';
const db = openDatabase(path, { seedDemo });
const server = createApp(db).listen(port, host, () => {
  console.log(`ParentLink API listening on http://${host}:${port}`);
});

function shutdown() {
  server.close(() => {
    db.close();
    process.exit(0);
  });
}
process.on('SIGINT', shutdown);
process.on('SIGTERM', shutdown);
