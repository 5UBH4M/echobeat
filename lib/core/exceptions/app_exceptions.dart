abstract class AppException implements Exception {
  final String message;
  AppException(this.message);

  @override
  String toString() => message;
}

class PermissionDeniedException extends AppException {
  PermissionDeniedException([String? message])
    : super(message ?? 'Permission denied');
}

class AudioLoadException extends AppException {
  AudioLoadException([String? message])
    : super(message ?? 'Failed to load audio file');
}

class DatabaseException extends AppException {
  DatabaseException([String? message])
    : super(message ?? 'Database operation failed');
}

class AudioServiceException extends AppException {
  AudioServiceException([String? message])
    : super(message ?? 'Audio service error');
}

class PlaybackException extends AppException {
  PlaybackException([String? message]) : super(message ?? 'Playback failed');
}

class NotFoundException extends AppException {
  NotFoundException([String? message]) : super(message ?? 'Resource not found');
}

class ValidationException extends AppException {
  ValidationException([String? message])
    : super(message ?? 'Validation failed');
}

class UnknownException extends AppException {
  UnknownException([String? message])
    : super(message ?? 'An unknown error occurred');
}
