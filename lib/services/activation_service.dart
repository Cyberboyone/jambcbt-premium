import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../config/constants.dart';
import '../models/entitlement.dart';
import 'entitlement_service.dart';
import 'installation_id_service.dart';

class ActivationResult {
  final bool success;
  final String message;
  final bool isReissue;
  final Entitlement? entitlement;

  const ActivationResult({
    required this.success,
    required this.message,
    this.isReissue = false,
    this.entitlement,
  });

  factory ActivationResult.success({
    required String message,
    bool isReissue = false,
    Entitlement? entitlement,
  }) {
    return ActivationResult(
      success: true,
      message: message,
      isReissue: isReissue,
      entitlement: entitlement,
    );
  }

  factory ActivationResult.failure(String message) {
    return ActivationResult(
      success: false,
      message: message,
    );
  }
}

/// Service that handles communicating with Supabase Edge Functions to redeem activation codes.
class ActivationService {
  static final ActivationService instance = ActivationService._internal();
  factory ActivationService() => instance;
  ActivationService._internal();

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
      headers: {
        'Content-Type': 'application/json',
      },
    ),
  );

  /// Validates and redeems a student activation code.
  Future<ActivationResult> redeemCode(String rawCode) async {
    final cleanCode = rawCode.trim().toUpperCase();

    // 1. Client-side sanity checks
    if (cleanCode.isEmpty) {
      return ActivationResult.failure('Please enter your activation code.');
    }

    if (cleanCode.length < 8) {
      return ActivationResult.failure(
          'Code is too short. Example format: JAMB-PREM-XXXX-XXXX');
    }

    try {
      final installationId = await InstallationIdService().getInstallationId();

      final endpoint =
          '${AppConstants.supabaseUrl}/functions/v1/redeem-activation';
      debugPrint('[ActivationService] Requesting redemption from: $endpoint');

      final response = await _dio.post(
        endpoint,
        options: Options(
          headers: {
            'apikey': AppConstants.supabaseAnonKey,
            'Authorization': 'Bearer ${AppConstants.supabaseAnonKey}',
          },
        ),
        data: {
          'code': cleanCode,
          'installation_id': installationId,
        },
      );

      final data = response.data;
      if (data is Map && data['success'] == true) {
        final entitlementMap = data['entitlement'] as Map?;
        final signatureHex = (data['signature'] as String?) ?? '';

        if (entitlementMap == null || signatureHex.isEmpty) {
          return ActivationResult.failure('Invalid server response signature.');
        }

        final entitlement = Entitlement.fromMap({
          ...entitlementMap,
          'signature_hex': signatureHex,
        });

        // Store and cryptographically verify locally
        final verified = await EntitlementService.instance
            .storeVerifiedEntitlement(entitlement);
        if (!verified) {
          return ActivationResult.failure(
              'Server cryptographic signature verification failed.');
        }

        final isReissue = data['is_reissue'] == true;
        return ActivationResult.success(
          message: isReissue
              ? 'Premium restored successfully on this device!'
              : 'JAMB CBT Premium activated successfully! You now have permanent offline access.',
          isReissue: isReissue,
          entitlement: entitlement,
        );
      } else {
        final errorMsg = data is Map && data['message'] != null
            ? data['message'].toString()
            : 'Activation failed. Please check your code.';
        return ActivationResult.failure(errorMsg);
      }
    } on DioException catch (e) {
      debugPrint('[ActivationService] Dio error: ${e.type} - ${e.message}');
      if (e.response != null && e.response?.data is Map) {
        final serverMsg = e.response?.data['message']?.toString();
        if (serverMsg != null && serverMsg.isNotEmpty) {
          return ActivationResult.failure(serverMsg);
        }
      }

      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.connectionError) {
        return ActivationResult.failure(
          'Internet connection error. Activation requires internet connection once to verify. After activation, everything works 100% offline.',
        );
      }

      return ActivationResult.failure(
          'Network communication error (${e.response?.statusCode ?? 'unreachable'}).');
    } catch (e) {
      debugPrint('[ActivationService] General exception: $e');
      return ActivationResult.failure(
          'An unexpected error occurred. Please try again.');
    }
  }
}
