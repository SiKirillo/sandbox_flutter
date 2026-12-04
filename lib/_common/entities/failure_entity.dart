part of '../common.dart';

/// Base type for all failure/error representations in the app.
/// Subclasses define specific failure kinds (e.g. [HttpFailure], [CommonFailure]).
/// Use [log] to send the failure to [LoggerService] when needed.
abstract class Failure {
  final String message;
  final String? description;
  final dynamic extra;
  final bool isIgnored;

  const Failure({
    required this.message,
    this.description,
    this.extra,
    this.isIgnored = false,
  });

  void log({bool isImportant = true}) {
    if (isImportant) {
      LoggerService.logError(
        '$runtimeType'
        '\nMessage: $message'
        '${description != null ? '\nDescription: $description' : ''}'
        '${extra != null ? '\nExtra: $extra' : ''}',
      );
    } else {
      LoggerService.logWarning(
        '$runtimeType'
        '\nMessage: $message'
        '${description != null ? '\nDescription: $description' : ''}'
        '${extra != null ? '\nExtra: $extra' : ''}',
      );
    }
  }
}