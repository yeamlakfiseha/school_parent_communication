# AI term summary feature

This feature is story 8 in `PROPOSAL.md`: a parent gets a short
plain-language summary of one child's term from the attendance, grades and
behavior records already shown in the app.

## Where it lives

| Part | Path |
|---|---|
| Domain models, request builder, guard, local template | `lib/features/ai_summary/domain/term_summary_models.dart` |
| Service interface | `lib/features/ai_summary/domain/term_summary_service.dart` |
| Real service (calls our server) | `lib/features/ai_summary/data/backend_term_summary_service.dart` |
| Fake service for tests | `lib/features/ai_summary/data/fake_term_summary_service.dart` |
| Providers (consent, service, state, confirmed summaries) | `lib/features/ai_summary/presentation/term_summary_providers.dart` |
| Screen | `lib/features/ai_summary/presentation/term_summary_screen.dart` |
| Server endpoint | `backend/src/ai_summary.js`, route in `backend/src/app.js` |
| Tests | `test/features/ai_summary/`, `backend/test/ai_summary.test.js` |

The old template-only screen in `lib/features/parent/presentation/` was
replaced by the new screen at the same route: `/parent/child/:studentId/summary`.

## Flow

1. The parent opens **Term summary** for a linked child.
2. The screen shows a disclosure: AI can be wrong, and the summary is not an
   official school report.
3. If the parent has not agreed yet, a consent card explains what is sent and
   what is not sent. No request is made before consent. The parent can also
   choose **Use template summary instead (no AI)**.
4. After consent, the parent taps **Generate AI summary**.
5. The app calls our Express server at `POST /api/term-summary`.
6. The server adds the AI provider key from its environment and calls the
   hosted model.
7. The app checks the answer, shows it as an **AI-generated draft**, and asks
   the parent to **Confirm summary** or **Discard**.
8. Only **Confirm summary** saves the summary in the app state. Nothing acts on
   the AI text before that confirmation.
9. On any failure the parent can retry or use the local template summary.
   The template is built on the phone and never calls AI.

Consent is stored for the current app session and can be withdrawn from the
summary screen. Confirmed summaries are kept in app memory for the session.

## Data sent to the AI service

The app builds `TermSummaryRequest` from one child's records and sends only:

- term name;
- attendance counts: `present`, `late`, `absent`;
- grades: subject and score;
- behavior notes: description and severity.

The app does not send the child's name or student ID. Before sending, the
request builder replaces the child's name (and name parts) and student ID in
free text with "the student". The server rejects any extra key such as
`studentId` or `studentName` with HTTP 400, so a name or ID cannot pass through
even if a client tries.

## Consent and disclosure

- Consent is explicit: the consent card is shown before any AI request, and
  the request is only made after the parent taps **Agree to use AI** and then
  **Generate AI summary**.
- The consent card lists what is sent (attendance counts, subject scores and
  behavior note descriptions), states that name and ID are not sent, and says
  that AI can be wrong.
- The disclosure chip **AI-assisted · not an official school report** is shown
  on the screen. Both the draft and confirmed cards repeat that the text is
  AI-generated and not an official school report.
- The parent can withdraw consent from the screen.

## Handling slow, refused and wrong answers

| Case | Where it is detected | What the parent sees | Fallback |
|---|---|---|---|
| Slow | Server timeout (`AI_TIMEOUT_MS`, default 8000 ms, returns 504 `slow`) or app timeout (`termSummaryTimeoutProvider`, default 15 s) | "The AI is taking too long" | **Try again** and **Use template summary** |
| Refused | Provider safety block or refusal finish reason (server 422 `refused`); refusal text caught by the answer guard | "The AI refused to write this summary" | **Try again** and **Use template summary** |
| Wrong answer | Server rejects empty/very long/unsafe text (502 `invalid`); app guard rejects empty, short, long, unsafe or personal-detail text and refusal phrases | "The AI answer looked wrong" | **Try again** and **Use template summary** |
| Unavailable | Missing server key or network/server failure (503) | "The AI summary is not available" | **Try again** and **Use template summary** |

Wrong answers are never shown as a draft and are never saved. Every failure
needs a parent action; the app does not silently replace the summary with AI
output or with the template.

## API key safety

- The key is read on the server from `GEMINI_API_KEY` (or `AI_API_KEY`).
- The key is never in Dart code, Dart defines, `pubspec.yaml`, tests or docs.
- The app only knows the URL of our server endpoint. It has no AI provider
  key.
- Error messages returned to the app do not include the key or provider URL.
- `.env` and `backend/data/` are ignored by Git.

Server environment variables (set in the server shell, never committed):

| Variable | Default | Meaning |
|---|---|---|
| `GEMINI_API_KEY` (or `AI_API_KEY`) | empty | AI provider key. Without it the endpoint returns 503 `unavailable`. |
| `AI_MODEL` | `gemini-3.5-flash-lite` | Hosted model name. |
| `AI_TIMEOUT_MS` | `8000` | Server wait before it returns 504 `slow`. |
| `AI_BASE_URL` | Gemini v1beta URL | Override for a proxy or test server. |

## Server endpoint

```http
POST /api/term-summary
Content-Type: application/json

{
  "term": "Term 1",
  "attendance": {"present": 8, "late": 1, "absent": 0},
  "grades": [{"subject": "Mathematics", "score": 88}],
  "behavior": [{"description": "Helped a classmate.", "severity": "low"}]
}
```

| Status | Body | Meaning |
|---|---|---|
| 200 | `{"summary": "..."}` | Answer ready for review |
| 400 | `{"error": "..."}` | Invalid input or extra field such as a name or ID |
| 422 | `{"error": "...", "code": "refused"}` | Provider refused or blocked the answer |
| 502 | `{"error": "...", "code": "invalid"}` | Provider returned an unusable answer |
| 504 | `{"error": "...", "code": "slow"}` | Provider took too long |
| 503 | `{"error": "...", "code": "unavailable"}` | No key configured or provider unavailable |

## Service interface and fake

`TermSummaryService` has one method:

```dart
Future<TermSummaryResult> summarize(TermSummaryRequest request);
```

- `BackendTermSummaryService` is the real implementation. It posts to our
  server with the shared `ApiClient` and maps timeouts and status codes to
  `slow`, `refused`, `invalid` and `unavailable`.
- `FakeTermSummaryService` is used by the tests. It records requests, can wait
  for a delay (to test the slow state), and returns a configurable result.

Tests use the fake. They check consent, disclosure, confirmation before
saving, discard, slow timeout and retry, refused and wrong answers, personal
name leakage, local template fallback, request redaction, guard rules and
status mapping.

## Run and verify

Start the backend with a key:

```sh
cd backend
npm ci
GEMINI_API_KEY=... npm start
```

Then run the app with the REST source:

```sh
flutter run --dart-define=USE_REST_API=true --dart-define=API_BASE_URL=http://10.0.2.2:3000
```

Without a key the app shows the unavailable state and the parent can use the
template summary.

```sh
flutter test test/features/ai_summary
cd backend && npm test
```

## Limits

- Consent and confirmed summaries are kept for the current app session, not
  written to the offline database yet.
- The app uses Gemini by default; another provider can be added behind the
  same server endpoint without changing the Flutter service interface.
- The AI summary is a helper only. The school's official reports remain the
  source of truth.
