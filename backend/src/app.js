import express from 'express';
import { readSchoolData, writeSchoolData } from './database.js';

export function createApp(db) {
  const app = express();
  app.disable('x-powered-by');
  app.use(express.json({ limit: '1mb' }));

  app.get('/health', (_req, res) => {
    try {
      db.prepare('SELECT id FROM attendance LIMIT 1').all();
      res.json({ status: 'ok', database: 'connected' });
    } catch {
      res.status(503).json({ error: 'Database unavailable' });
    }
  });

  app.get('/api/school-data', (_req, res) => {
    try {
      res.json(readSchoolData(db));
    } catch {
      res.status(503).json({ error: 'School data unavailable' });
    }
  });

  app.post('/api/school-data', (req, res) => {
    try {
      writeSchoolData(db, req.body);
      res.json({ ok: true });
    } catch (error) {
      if (error instanceof TypeError) {
        res.status(400).json({ error: error.message });
      } else {
        res.status(503).json({ error: 'School data unavailable' });
      }
    }
  });

  app.use((error, _req, res, _next) => {
    if (error.type === 'entity.parse.failed') {
      res.status(400).json({ error: 'Invalid JSON' });
    } else if (error.type === 'entity.too.large') {
      res.status(413).json({ error: 'Request too large' });
    } else {
      res.status(500).json({ error: 'Request failed' });
    }
  });

  return app;
}
