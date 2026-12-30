import 'package:flutter_test/flutter_test.dart';
import 'package:libraryhub/core/network/api_error.dart';

void main() {
  test('server failures do not expose response details', () {
    final failure = ApiFailure.fromResponse(500, {
      'message': 'SQLSTATE[HY000]: internal database details',
      'status': 'server_error',
    });

    expect(
      failure.message,
      'The server encountered an error. Please try again later.',
    );
    expect(failure.statusCode, 500);
    expect(failure.fieldErrors, isEmpty);
    expect(failure.status, isNull);
  });

  test('validation failures retain their API message and field errors', () {
    final failure = ApiFailure.fromResponse(422, {
      'message': 'The given data was invalid.',
      'errors': {
        'email': ['The email field is required.'],
      },
    });

    expect(failure.message, 'The given data was invalid.');
    expect(failure.statusCode, 422);
    expect(failure.fieldErrors['email'], ['The email field is required.']);
  });
}
