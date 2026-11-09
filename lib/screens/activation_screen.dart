import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/theme.dart';
import '../config/constants.dart';
import '../services/activation_service.dart';
import '../services/entitlement_service.dart';
import '../services/installation_id_service.dart';

class ActivationScreen extends StatefulWidget {
  const ActivationScreen({super.key});

  @override
  State<ActivationScreen> createState() => _ActivationScreenState();
}

class _ActivationScreenState extends State<ActivationScreen> {
  final TextEditingController _codeController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  String _installationId = '';

  @override
  void initState() {
    super.initState();
    _loadInstallationId();
  }

  Future<void> _loadInstallationId() async {
    final id = await InstallationIdService().getInstallationId();
    if (mounted) {
      setState(() {
        _installationId = id;
      });
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _handleActivation() async {
    final code = _codeController.text.trim();
    if (code.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter your activation code.';
        _successMessage = null;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
    });

    final result = await ActivationService.instance.redeemCode(code);

    if (mounted) {
      setState(() {
        _isLoading = false;
        if (result.success) {
          _successMessage = result.message;
          _errorMessage = null;
          _codeController.clear();
        } else {
          _errorMessage = result.message;
          _successMessage = null;
        }
      });
    }
  }

  Future<void> _openWhatsApp({String? customMessage}) async {
    final cleanPhone =
        AppConstants.supportWhatsAppPhone.replaceAll(RegExp(r'[^0-9]'), '');
    final msg = customMessage ?? AppConstants.supportWhatsAppDefaultMessage;
    final encodedMsg = Uri.encodeComponent(msg);
    final url = Uri.parse('https://wa.me/$cleanPhone?text=$encodedMsg');

    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  'Could not open WhatsApp. Support number: ${AppConstants.supportWhatsAppPhone}'),
              backgroundColor: AppColors.primary,
            ),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text('Support WhatsApp: ${AppConstants.supportWhatsAppPhone}'),
            backgroundColor: AppColors.primary,
          ),
        );
      }
    }
  }

  Future<void> _callSupport() async {
    final url = Uri.parse('tel:${AppConstants.supportWhatsAppPhone}');
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Could not open dialer. Support number: ${AppConstants.supportWhatsAppPhone}'),
            backgroundColor: AppColors.primary,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Call support: ${AppConstants.supportWhatsAppPhone}'),
            backgroundColor: AppColors.primary,
          ),
        );
      }
    }
  }

  void _requestDeviceReset() {
    final msg =
        'Hello Admin! I recently changed my phone and would like to reset my JAMB CBT Premium activation.\n\nMy New Installation ID is: $_installationId';
    Clipboard.setData(ClipboardData(text: _installationId));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content:
              Text('Installation ID copied to clipboard! Opening WhatsApp...')),
    );
    _openWhatsApp(customMessage: msg);
  }

  @override
  Widget build(BuildContext context) {
    AppThemeScope.of(context);
    final isPremium = EntitlementService.instance.isPremium;
    final entitlement = EntitlementService.instance.currentEntitlement;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Direct Premium Activation',
            style: TextStyle(
                fontWeight: FontWeight.w800, color: AppColors.primary)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Premium Status Card
              Container(
                decoration: BoxDecoration(
                  gradient: isPremium
                      ? AppColors.primaryGradient
                      : AppColors.goldGradient,
                  borderRadius: BorderRadius.circular(20.0),
                  boxShadow: AppColors.clayShadowLarge,
                ),
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    Icon(
                      isPremium
                          ? Icons.verified_rounded
                          : Icons.workspace_premium_rounded,
                      color: AppColors.onPrimary,
                      size: 40.0,
                    ),
                    const SizedBox(width: 16.0),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isPremium ? 'PREMIUM ACTIVE' : 'DIRECT EDITION',
                            style: TextStyle(
                              color: AppColors.onPrimary.withOpacity(0.85),
                              fontSize: 12.0,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.0,
                            ),
                          ),
                          const SizedBox(height: 3.0),
                          Text(
                            isPremium
                                ? 'Lifetime Offline Access'
                                : '₦1,000 One-Time Payment',
                            style: const TextStyle(
                              color: AppColors.onPrimary,
                              fontSize: 18.0,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          if (isPremium && entitlement != null) ...[
                            const SizedBox(height: 4.0),
                            Text(
                              'Activated on this device • Works 100% offline',
                              style: TextStyle(
                                  color: AppColors.onPrimary.withOpacity(0.8),
                                  fontSize: 11.0),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24.0),

              // Activation Code Input Section (if not active)
              if (!isPremium) ...[
                Text(
                  'Enter Activation Code',
                  style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary),
                ),
                const SizedBox(height: 6.0),
                Text(
                  'Paste the unique activation code sent to you on WhatsApp after confirming payment.',
                  style: TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                      height: 1.4),
                ),
                const SizedBox(height: 14.0),

                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16.0),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _codeController,
                          textCapitalization: TextCapitalization.characters,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.bold,
                            fontSize: 15.0,
                            letterSpacing: 1.5,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'JAMB-PREM-XXXX-XXXX',
                            hintStyle: TextStyle(
                                letterSpacing: 1.0,
                                fontSize: 13.0,
                                fontWeight: FontWeight.normal),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 16.0, vertical: 14.0),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.paste_rounded,
                            color: AppColors.primary),
                        tooltip: 'Paste from Clipboard',
                        onPressed: () async {
                          final data = await Clipboard.getData('text/plain');
                          if (data != null && data.text != null) {
                            _codeController.text =
                                data.text!.trim().toUpperCase();
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14.0),

                // Activate Button
                SizedBox(
                  width: double.infinity,
                  height: 50.0,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleActivation,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14.0)),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2.5),
                          )
                        : const Text(
                            'Activate Premium Now',
                            style: TextStyle(
                                fontSize: 15.0, fontWeight: FontWeight.w800),
                          ),
                  ),
                ),
                const SizedBox(height: 16.0),
              ],

              // Feedback Messages
              if (_errorMessage != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 16.0),
                  padding: const EdgeInsets.all(14.0),
                  decoration: BoxDecoration(
                    color: AppColors.destructive.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12.0),
                    border: Border.all(
                        color: AppColors.destructive.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.error_outline_rounded,
                              color: AppColors.destructive, size: 22.0),
                          const SizedBox(width: 10.0),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: const TextStyle(
                                  color: AppColors.destructive,
                                  fontSize: 12.5,
                                  height: 1.3),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8.0),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () => _openWhatsApp(
                            customMessage:
                                'Hello! I need help with my JAMB CBT Premium activation. Error: $_errorMessage',
                          ),
                          icon: const Icon(Icons.chat_rounded,
                              size: 15, color: AppColors.primary),
                          label: const Text('Contact WhatsApp Support',
                              style: TextStyle(
                                  fontSize: 12.0,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary)),
                        ),
                      ),
                    ],
                  ),
                ),

              if (_successMessage != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 16.0),
                  padding: const EdgeInsets.all(14.0),
                  decoration: BoxDecoration(
                    color: AppColors.correctLight,
                    borderRadius: BorderRadius.circular(12.0),
                    border:
                        Border.all(color: AppColors.correct.withOpacity(0.4)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_rounded,
                          color: AppColors.correct, size: 22.0),
                      const SizedBox(width: 10.0),
                      Expanded(
                        child: Text(
                          _successMessage!,
                          style: const TextStyle(
                              color: AppColors.correct,
                              fontSize: 13.0,
                              fontWeight: FontWeight.w600,
                              height: 1.3),
                        ),
                      ),
                    ],
                  ),
                ),

              // WhatsApp Purchase Action
              if (!isPremium) ...[
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.coinsLight,
                    borderRadius: BorderRadius.circular(16.0),
                    border:
                        Border.all(color: AppColors.accent.withOpacity(0.3)),
                  ),
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.chat_rounded,
                              color: AppColors.accent, size: 22.0),
                          const SizedBox(width: 10.0),
                          Text(
                            'Don\'t have an activation code?',
                            style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                                fontSize: 14.0),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6.0),
                      Text(
                        'Send ₦1,000 via direct bank transfer and receive your instant activation code on WhatsApp.',
                        style: TextStyle(
                            fontSize: 12.0,
                            color: AppColors.textSecondary,
                            height: 1.3),
                      ),
                      const SizedBox(height: 12.0),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 44.0,
                              child: OutlinedButton.icon(
                                onPressed: () => _openWhatsApp(),
                                icon: const Icon(Icons.phone_android_rounded,
                                    size: 18),
                                label: const Text('WhatsApp'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.accent,
                                  side: const BorderSide(
                                      color: AppColors.accent, width: 1.5),
                                  shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(10.0)),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10.0),
                          Expanded(
                            child: SizedBox(
                              height: 44.0,
                              child: OutlinedButton.icon(
                                onPressed: _callSupport,
                                icon: const Icon(Icons.call_rounded, size: 18),
                                label: const Text('Call Admin'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.primary,
                                  side: const BorderSide(
                                      color: AppColors.primary, width: 1.5),
                                  shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(10.0)),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24.0),
              ],

              // Offline & Device Policy Assurance
              Container(
                decoration: BoxDecoration(
                  color: AppColors.glassBg,
                  borderRadius: BorderRadius.circular(16.0),
                  border: Border.all(color: AppColors.glassBorder),
                ),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Direct Edition Policy',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                          fontSize: 13.5),
                    ),
                    const SizedBox(height: 10.0),
                    _buildPolicyRow(
                      Icons.wifi_off_rounded,
                      '100% Offline After Activation',
                      'Internet is only needed once to validate your code. After that, all questions and study materials work completely offline.',
                    ),
                    _buildPolicyRow(
                      Icons.phone_android_rounded,
                      'One Code = One Device',
                      'Each code binds securely to one phone. If you replace or upgrade your phone, contact WhatsApp support to reset your activation.',
                    ),
                    _buildPolicyRow(
                      Icons.all_inclusive_rounded,
                      'Lifetime Access',
                      'No monthly or yearly renewals. ₦1,000 gives you permanent access on your device.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20.0),

              // Device Reset Support Section
              Container(
                padding: const EdgeInsets.all(14.0),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14.0),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Icon(Icons.phonelink_erase_rounded,
                        color: AppColors.textMuted, size: 22.0),
                    const SizedBox(width: 12.0),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Changed your phone?',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13.0,
                                  color: AppColors.textPrimary)),
                          Text('Message support to reset your code',
                              style: TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: _requestDeviceReset,
                      child: const Text('Reset Phone',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24.0),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPolicyRow(IconData icon, String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20.0, color: AppColors.primary),
          const SizedBox(width: 12.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13.0,
                        color: AppColors.textPrimary)),
                const SizedBox(height: 2.0),
                Text(body,
                    style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                        height: 1.35)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
