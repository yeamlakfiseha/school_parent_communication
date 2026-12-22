// A small local REST server that answers the school-data route the app needs.
//
// Use it to show the REST integration without the Express backend:
//   dart run tool/fake_school_server.dart
//   flutter run --dart-define=USE_REST_API=true \
//               --dart-define=API_BASE_URL=http://10.0.2.2:3999
//
// The answer below is the same shape as `docs/rest-api.md`.

import 'dart:convert';
import 'dart:io';

const int port = 3999;

const Map<String, Object> schoolData = {
  'attendance': [
    {
      'id': 'a1',
      'studentId': 's-101',
      'date': '2026-12-20T08:00:00.000',
      'status': 'present',
      'recordedBy': 'Ms. Selam',
    },
    {
      'id': 'a2',
      'studentId': 's-102',
      'date': '2026-12-20T08:00:00.000',
      'status': 'late',
      'recordedBy': 'Mr. Dawit',
    },
  ],
  'grades': [
    {
      'id': 'g1',
      'studentId': 's-101',
      'subject': 'Mathematics',
      'score': 88,
      'term': 'Term 1',
      'date': '2026-12-18T00:00:00.000',
      'recordedBy': 'Ms. Selam',
    },
    {
      'id': 'g2',
      'studentId': 's-101',
      'subject': 'English',
      'score': 76,
      'term': 'Term 1',
      'date': '2026-12-18T00:00:00.000',
      'recordedBy': 'Ms. Selam',
    },
  ],
  'behaviorReports': [
    {
      'id': 'b1',
      'studentId': 's-101',
      'description': 'Helped a classmate.',
      'severity': 'low',
      'status': 'Positive note',
      'date': '2026-12-19T00:00:00.000',
      'reportedBy': 'Ms. Selam',
    },
  ],
  'checkInOut': [
    {
      'id': 'c1',
      'studentId': 's-101',
      'checkedIn': true,
      'time': '2026-12-20T07:42:00.000',
      'recordedBy': 'Gate staff',
    },
  ],
  'announcements': [
    {
      'id': 'n1',
      'title': 'Science afternoon',
      'message': 'Join us in the hall at 14:00.',
      'kind': 'Event',
      'date': '2026-12-22T00:00:00.000',
      'createdBy': 'School office',
    },
  ],
  'schedule': [
    {
      'id': 'sc1',
      'title': 'Term 1 assessments',
      'startDate': '2026-12-26T00:00:00.000',
      'endDate': '2026-12-31T00:00:00.000',
      'description': 'Bring the required materials.',
    },
  ],
};

Future<void> main() async {
  final server = await HttpServer.bind(InternetAddress.anyIPv4, port);
  stdout.writeln('Fake school server on http://127.0.0.1:$port');
  stdout.writeln('Route: GET and POST /api/school-data');
  await for (final request in server) {
    if (request.uri.path != '/api/school-data') {
      request.response.statusCode = HttpStatus.notFound;
      await request.response.close();
      continue;
    }
    if (request.method == 'GET') {
      request.response.headers.contentType = ContentType.json;
      request.response.write(jsonEncode(schoolData));
    } else if (request.method == 'POST') {
      final body = await utf8.decoder.bind(request).join();
      stdout.writeln('POST /api/school-data (${body.length} bytes) accepted');
      request.response.statusCode = HttpStatus.noContent;
    } else {
      request.response.statusCode = HttpStatus.methodNotAllowed;
    }
    await request.response.close();
  }
}
