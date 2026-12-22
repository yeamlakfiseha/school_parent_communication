import express from 'express';
import { readSchoolData } from './database.js';

export function createApp(db) {
  const app = express();
  app.disable('x-powered-by');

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

  return app;
}
