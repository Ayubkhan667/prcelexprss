import 'package:dio/dio.dart';

class AccountDeletionRequestService {
  AccountDeletionRequestService({
    required Dio client,
    required bool canUseRemote,
  })  : _client = client,
        _canUseRemote = canUseRemote;

  static const _endpoint = '/account-deletion-requests';
  static const _submittedMessage =
      'Your account deletion request has been submitted for review.';
  static const _duplicateMessage =
      'You already have an active account deletion request.';
  static const _authMessage = 'Please sign in again and try again.';
  static const _rateLimitMessage =
      'Too many attempts. Please wait and try again later.';
  static const _networkMessage =
      'Please check your internet connection and try again.';
  static const _configurationMessage =
      'Account deletion requests are unavailable until the API server is configured.';
  static const _validationMessage = 'Please review your reason and try again.';
  static const _fallbackMessage =
      'Deletion request could not be submitted right now.';

  final Dio _client;
  final bool _canUseRemote;

  Future<AccountDeletionRequestResult> submitRequest({
    String? reason,
  }) async {
    if (!_canUseRemote) {
      return AccountDeletionRequestResult.failed(_configurationMessage);
    }

    final trimmedReason = reason?.trim();
    final payload = <String, dynamic>{};
    if (trimmedReason != null && trimmedReason.isNotEmpty) {
      payload['reason'] = trimmedReason;
    }

    try {
      final response = await _client.post(_endpoint, data: payload);
      return AccountDeletionRequestResult.submitted(
        _readMessage(response.data) ?? _submittedMessage,
      );
    } on DioException catch (error) {
      final statusCode = error.response?.statusCode;
      if (statusCode == 409) {
        return AccountDeletionRequestResult.duplicate(
          _readMessage(error.response?.data) ?? _duplicateMessage,
        );
      }
      if (statusCode == 401) {
        return AccountDeletionRequestResult.failed(_authMessage);
      }
      if (statusCode == 429) {
        return AccountDeletionRequestResult.failed(
          _readMessage(error.response?.data) ?? _rateLimitMessage,
        );
      }
      if (statusCode == 422) {
        return AccountDeletionRequestResult.failed(
          _firstValidationMessage(error.response?.data) ?? _validationMessage,
        );
      }
      if (_isNetworkError(error)) {
        return AccountDeletionRequestResult.failed(_networkMessage);
      }

      return AccountDeletionRequestResult.failed(
        _readMessage(error.response?.data) ?? _fallbackMessage,
      );
    } catch (_) {
      return AccountDeletionRequestResult.failed(_fallbackMessage);
    }
  }

  String? _readMessage(Object? data) {
    if (data is Map<String, dynamic>) {
      final message = data['message'];
      if (message is String && message.trim().isNotEmpty) {
        return message.trim();
      }
    }
    return null;
  }

  String? _firstValidationMessage(Object? data) {
    if (data is! Map<String, dynamic>) {
      return null;
    }

    final errors = data['errors'];
    if (errors is! Map<String, dynamic>) {
      return null;
    }

    for (final value in errors.values) {
      if (value is List && value.isNotEmpty) {
        final first = value.first;
        if (first is String && first.trim().isNotEmpty) {
          return first.trim();
        }
      }
    }

    return null;
  }

  bool _isNetworkError(DioException error) {
    return error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout;
  }
}

class AccountDeletionRequestResult {
  final bool submitted;
  final bool duplicate;
  final String message;

  AccountDeletionRequestResult._({
    required this.submitted,
    required this.duplicate,
    required this.message,
  });

  AccountDeletionRequestResult.submitted([String? message])
      : this._(
          submitted: true,
          duplicate: false,
          message: message ??
              'Your account deletion request has been submitted for review.',
        );

  AccountDeletionRequestResult.duplicate([String? message])
      : this._(
          submitted: false,
          duplicate: true,
          message:
              message ?? 'You already have an active account deletion request.',
        );

  AccountDeletionRequestResult.failed(String message)
      : this._(
          submitted: false,
          duplicate: false,
          message: message,
        );
}
