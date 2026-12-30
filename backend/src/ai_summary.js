// Server-side AI term summary.
//
// The AI provider key is read from the server environment only. It is never
// sent to the app and never written to the repository. The app sends only
// anonymous school records: attendance counts, subject scores and behavior
// note descriptions, without a student name or ID.

const SYSTEM_PROMPT =
  'You write a short plain-language school term summary for a parent. ' +
  'Use only the records given. Do not invent facts. Do not address the child ' +
  'by name; no names or IDs are provided. Do not give medical, legal or ' +
  'disciplinary advice. Do not call this an official school report.';

const DEFAULT_BASE_URL = 'https://generativelanguage.googleapis.com/v1beta/models';
const DEFAULT_MODEL = 'gemini-3.5-flash-lite';

export class AiSummaryError extends Error {
  constructor(code, message, status) {
    super(message);
    this.name = 'AiSummaryError';
    this.code = code;
    this.status = status;
  }
}

function invalid() {
  throw new TypeError('Invalid term summary request');
}

// Accept only the anonymous fields. A request that carries a name, student ID
// or any other extra key is rejected before it can reach the AI provider.
export function parseTermSummaryInput(body) {
  if (!body || typeof body !== 'object' || Array.isArray(body)) invalid();
  const allowed = ['term', 'attendance', 'grades', 'behavior'];
  if (Object.keys(body).some((key) => !allowed.includes(key))) invalid();

  const { term, attendance, grades, behavior } = body;
  if (typeof term !== 'string' || !term.trim() || term.length > 80) invalid();

  if (!attendance || typeof attendance !== 'object' || Array.isArray(attendance)) {
    invalid();
  }
  const counts = ['present', 'late', 'absent'];
  if (Object.keys(attendance).some((key) => !counts.includes(key))) invalid();
  for (const key of counts) {
    const value = attendance[key];
    if (!Number.isInteger(value) || value < 0 || value > 1000) invalid();
  }

  if (!Array.isArray(grades) || grades.length > 100) invalid();
  const cleanGrades = grades.map((grade) => {
    if (!grade || typeof grade !== 'object' || Array.isArray(grade)) invalid();
    if (Object.keys(grade).some((key) => !['subject', 'score'].includes(key))) {
      invalid();
    }
    if (
      typeof grade.subject !== 'string' ||
      !grade.subject.trim() ||
      grade.subject.length > 100
    ) {
      invalid();
    }
    if (
      typeof grade.score !== 'number' ||
      !Number.isFinite(grade.score) ||
      grade.score < 0 ||
      grade.score > 100
    ) {
      invalid();
    }
    return { subject: grade.subject.trim(), score: grade.score };
  });

  if (!Array.isArray(behavior) || behavior.length > 100) invalid();
  const severities = ['low', 'medium', 'high'];
  const cleanBehavior = behavior.map((note) => {
    if (!note || typeof note !== 'object' || Array.isArray(note)) invalid();
    if (
      Object.keys(note).some((key) => !['description', 'severity'].includes(key))
    ) {
      invalid();
    }
    if (
      typeof note.description !== 'string' ||
      !note.description.trim() ||
      note.description.length > 500
    ) {
      invalid();
    }
    if (!severities.includes(note.severity)) invalid();
    return { description: note.description.trim(), severity: note.severity };
  });

  return {
    term: term.trim(),
    attendance: {
      present: attendance.present,
      late: attendance.late,
      absent: attendance.absent,
    },
    grades: cleanGrades,
    behavior: cleanBehavior,
  };
}

export function buildTermSummaryPrompt(input) {
  return [
    'Write a short plain-language term summary for a parent.',
    'Use only the school records below. Do not invent facts.',
    'Mention attendance, the strongest subject, a subject that needs practice,',
    'and any behavior concerns. Write 3 to 5 complete sentences.',
    'Do not use names or IDs. Do not call it an official school report.',
    '',
    JSON.stringify(input),
  ].join('\n');
}

// Builds the real Gemini-backed service. Callers can pass a fake fetch in tests.
export function createGeminiSummaryService({
  apiKey = process.env.GEMINI_API_KEY ?? process.env.AI_API_KEY ?? '',
  model = process.env.AI_MODEL ?? DEFAULT_MODEL,
  baseUrl = process.env.AI_BASE_URL ?? DEFAULT_BASE_URL,
  timeoutMs = Number(process.env.AI_TIMEOUT_MS ?? 8000),
  fetchImpl = globalThis.fetch,
} = {}) {
  const configured = typeof apiKey === 'string' && apiKey.trim().length > 0;
  return {
    configured,
    async summarize(input) {
      if (!configured) {
        throw new AiSummaryError(
          'unavailable',
          'AI summary is not configured on the server.',
          503,
        );
      }
      const url =
        `${String(baseUrl).replace(/\/$/, '')}/${encodeURIComponent(model)}` +
        `:generateContent?key=${encodeURIComponent(apiKey)}`;
      let response;
      try {
        response = await fetchImpl(url, {
          method: 'POST',
          headers: { 'content-type': 'application/json' },
          body: JSON.stringify({
            systemInstruction: { parts: [{ text: SYSTEM_PROMPT }] },
            contents: [{ role: 'user', parts: [{ text: buildTermSummaryPrompt(input) }] }],
            generationConfig: { temperature: 0.2, maxOutputTokens: 2000 },
          }),
          signal: AbortSignal.timeout(timeoutMs),
        });
      } catch (error) {
        if (error?.name === 'TimeoutError' || error?.name === 'AbortError') {
          throw new AiSummaryError(
            'slow',
            'The AI service took too long to answer.',
            504,
          );
        }
        throw new AiSummaryError(
          'unavailable',
          'The AI service could not be reached.',
          503,
        );
      }
      if (!response.ok) {
        throw new AiSummaryError(
          'unavailable',
          'The AI service is not available right now.',
          503,
        );
      }
      let data;
      try {
        data = await response.json();
      } catch {
        throw new AiSummaryError(
          'invalid',
          'The AI service sent an answer the server cannot read.',
          502,
        );
      }
      const blockReason = data?.promptFeedback?.blockReason;
      const candidate = data?.candidates?.[0];
      const finishReason = candidate?.finishReason;
      const refusalReasons = [
        'SAFETY',
        'RECITATION',
        'BLOCKLIST',
        'PROHIBITED_CONTENT',
        'SPII',
      ];
      if (blockReason || refusalReasons.includes(finishReason)) {
        throw new AiSummaryError(
          'refused',
          'The AI service refused to write this summary.',
          422,
        );
      }
      const parts = candidate?.content?.parts;
      const text = Array.isArray(parts)
        ? parts
            .map((part) => (typeof part?.text === 'string' ? part.text : ''))
            .join(' ')
            .trim()
        : '';
      if (!text) {
        throw new AiSummaryError(
          'invalid',
          'The AI service returned an empty summary.',
          502,
        );
      }
      if (text.length > 1500 || text.includes('<script')) {
        throw new AiSummaryError(
          'invalid',
          'The AI service sent an answer the server cannot use.',
          502,
        );
      }
      return text;
    },
  };
}
