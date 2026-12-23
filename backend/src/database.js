import { DatabaseSync } from 'node:sqlite';
import { mkdirSync } from 'node:fs';
import { dirname } from 'node:path';

const schema = `
  CREATE TABLE attendance (
    id TEXT PRIMARY KEY, student_id TEXT NOT NULL, date TEXT NOT NULL,
    status TEXT NOT NULL, recorded_by TEXT NOT NULL
  );
  CREATE TABLE grades (
    id TEXT PRIMARY KEY, student_id TEXT NOT NULL, subject TEXT NOT NULL,
    score REAL NOT NULL, term TEXT NOT NULL, date TEXT NOT NULL,
    recorded_by TEXT NOT NULL
  );
  CREATE TABLE behavior_reports (
    id TEXT PRIMARY KEY, student_id TEXT NOT NULL, description TEXT NOT NULL,
    severity TEXT NOT NULL, status TEXT NOT NULL, date TEXT NOT NULL,
    reported_by TEXT NOT NULL
  );
  CREATE TABLE check_in_out (
    id TEXT PRIMARY KEY, student_id TEXT NOT NULL, checked_in INTEGER NOT NULL,
    time TEXT NOT NULL, recorded_by TEXT NOT NULL
  );
  CREATE TABLE announcements (
    id TEXT PRIMARY KEY, title TEXT NOT NULL, message TEXT NOT NULL,
    kind TEXT NOT NULL, date TEXT NOT NULL, created_by TEXT NOT NULL
  );
  CREATE TABLE schedule (
    id TEXT PRIMARY KEY, title TEXT NOT NULL, start_date TEXT NOT NULL,
    end_date TEXT NOT NULL, description TEXT NOT NULL
  );
`;

// Synthetic records mirror the IDs used by the Flutter demo.
function seed(db) {
  const now = Date.now();
  const date = (days) => new Date(now + days * 86400000).toISOString();
  db.prepare('INSERT INTO attendance VALUES (?, ?, ?, ?, ?)')
    .run('a1', 's-101', date(0), 'present', 'Ms. Selam');
  db.prepare('INSERT INTO grades VALUES (?, ?, ?, ?, ?, ?, ?)')
    .run('g1', 's-101', 'Mathematics', 88, 'Term 1', date(-4), 'Ms. Selam');
  db.prepare('INSERT INTO behavior_reports VALUES (?, ?, ?, ?, ?, ?, ?)')
    .run('b1', 's-101', 'Helped a classmate during group work.', 'low',
      'Positive note', date(-1), 'Ms. Selam');
  db.prepare('INSERT INTO check_in_out VALUES (?, ?, ?, ?, ?)')
    .run('c1', 's-101', 1, date(0), 'Gate staff');
  db.prepare('INSERT INTO announcements VALUES (?, ?, ?, ?, ?, ?)')
    .run('n1', 'Family science afternoon', 'Join us in the school hall.',
      'Event', date(2), 'School office');
  db.prepare('INSERT INTO schedule VALUES (?, ?, ?, ?, ?)')
    .run('sc1', 'Term assessments', date(5), date(6), 'Bring required materials.');
}

export function openDatabase(path, { seedDemo = true } = {}) {
  if (path !== ':memory:') mkdirSync(dirname(path), { recursive: true });
  const db = new DatabaseSync(path);
  try {
    const version = db.prepare('PRAGMA user_version').get().user_version;
    if (version === 0) {
      db.exec('BEGIN');
      try {
        db.exec(schema);
        if (seedDemo) seed(db);
        db.exec('PRAGMA user_version = 1; COMMIT');
      } catch (error) {
        db.exec('ROLLBACK');
        throw error;
      }
    } else if (version !== 1) {
      throw new Error(`Unsupported database schema version ${version}`);
    }
    return db;
  } catch (error) {
    db.close();
    throw error;
  }
}

export function readSchoolData(db) {
  const rows = (sql) => db.prepare(sql).all();
  return {
    attendance: rows('SELECT id, student_id AS studentId, date, status, recorded_by AS recordedBy FROM attendance ORDER BY id'),
    grades: rows('SELECT id, student_id AS studentId, subject, score, term, date, recorded_by AS recordedBy FROM grades ORDER BY id'),
    behaviorReports: rows('SELECT id, student_id AS studentId, description, severity, status, date, reported_by AS reportedBy FROM behavior_reports ORDER BY id'),
    checkInOut: rows('SELECT id, student_id AS studentId, checked_in AS checkedIn, time, recorded_by AS recordedBy FROM check_in_out ORDER BY id')
      .map((row) => ({ ...row, checkedIn: Boolean(row.checkedIn) })),
    announcements: rows('SELECT id, title, message, kind, date, created_by AS createdBy FROM announcements ORDER BY id'),
    schedule: rows('SELECT id, title, start_date AS startDate, end_date AS endDate, description FROM schedule ORDER BY id'),
  };
}

// The Flutter repository saves a complete snapshot. Validate it before any
// deletion and replace all six collections in one transaction.
export function writeSchoolData(db, data) {
  const string = (value) => typeof value === 'string' && value.length > 0;
  const date = (value) => string(value) && Number.isFinite(Date.parse(value));
  const number = (value) => typeof value === 'number' && Number.isFinite(value);
  const boolean = (value) => typeof value === 'boolean';
  const oneOf = (...values) => (value) => values.includes(value);
  const tables = [
    ['attendance', 'attendance', { id: string, studentId: string, date, status: oneOf('present', 'absent', 'late'), recordedBy: string }],
    ['grades', 'grades', { id: string, studentId: string, subject: string, score: number, term: string, date, recordedBy: string }],
    ['behaviorReports', 'behavior_reports', { id: string, studentId: string, description: string, severity: oneOf('low', 'medium', 'high'), status: string, date, reportedBy: string }],
    ['checkInOut', 'check_in_out', { id: string, studentId: string, checkedIn: boolean, time: date, recordedBy: string }],
    ['announcements', 'announcements', { id: string, title: string, message: string, kind: string, date, createdBy: string }],
    ['schedule', 'schedule', { id: string, title: string, startDate: date, endDate: date, description: string }],
  ];
  if (!data || typeof data !== 'object') throw new TypeError('Invalid snapshot');
  for (const [key, , fields] of tables) {
    const records = data[key];
    if (!Array.isArray(records) || records.length > 10000) throw new TypeError(`Invalid ${key}`);
    const ids = new Set();
    for (const record of records) {
      if (!record || typeof record !== 'object' ||
          Object.entries(fields).some(([field, valid]) => !valid(record[field])) ||
          ids.has(record.id)) throw new TypeError(`Invalid ${key} record`);
      ids.add(record.id);
    }
  }
  db.exec('BEGIN');
  try {
    for (const [key, table, fields] of tables) {
      db.exec(`DELETE FROM ${table}`);
      const columns = Object.keys(fields);
      const insert = db.prepare(`INSERT INTO ${table} VALUES (${columns.map(() => '?').join(', ')})`);
      for (const record of data[key]) {
        insert.run(...columns.map((field) =>
          typeof record[field] === 'boolean' ? Number(record[field]) : record[field]));
      }
    }
    db.exec('COMMIT');
  } catch (error) {
    db.exec('ROLLBACK');
    throw error;
  }
}
