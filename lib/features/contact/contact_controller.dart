import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../services/analytics_service.dart';

class ContactController extends GetxController {
  ContactController({Future<bool> Function(Uri)? openDraft})
    : _openDraft = openDraft ?? _launchExternalDraft;

  final Future<bool> Function(Uri) _openDraft;

  static Future<bool> _launchExternalDraft(Uri uri) =>
      launchUrl(uri, mode: LaunchMode.externalApplication);

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController messageController = TextEditingController();

  final nameError = RxnString();
  final emailError = RxnString();
  final messageError = RxnString();
  final launchError = RxnString();

  final _hoverStates = <String, bool>{}.obs;

  bool isHovered(String key) {
    return _hoverStates[key] ?? false;
  }

  void setHovered(String key, bool value) {
    if (_hoverStates[key] != value) {
      _hoverStates[key] = value;
    }
  }

  final _isSending = false.obs;
  bool get isSending => _isSending.value;

  final selectedScopes = <String>{}.obs;

  void toggleScope(String scope) {
    if (selectedScopes.contains(scope)) {
      selectedScopes.remove(scope);
    } else {
      selectedScopes.add(scope);
    }
  }

  void _setSending(bool value) {
    _isSending.value = value;
  }

  Future<void> sendEmail() async {
    if (isSending) return;
    launchError.value = null;
    final String name = nameController.text.trim();
    final String email = emailController.text.trim();
    final String message = messageController.text.trim();

    nameError.value = name.isEmpty ? 'Please enter your name' : null;
    emailError.value = email.isEmpty
        ? 'Please enter your email'
        : (GetUtils.isEmail(email) ? null : 'Enter a valid email address');
    messageError.value = message.isEmpty ? 'Please enter a message' : null;

    if (nameError.value != null ||
        emailError.value != null ||
        messageError.value != null) {
      return;
    }

    _setSending(true);

    try {
      String? encodeQueryParameters(Map<String, String> params) {
        return params.entries
            .map(
              (MapEntry<String, String> e) =>
                  '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}',
            )
            .join('&');
      }

      final String scopesText = selectedScopes.isNotEmpty
          ? ' [${selectedScopes.join(', ')}]'
          : '';

      final Uri emailUri = Uri(
        scheme: 'mailto',
        path: 'fazalehaq37405@gmail.com',
        query: encodeQueryParameters(<String, String>{
          'subject': 'Portfolio Dispatch$scopesText: from $name',
          'body':
              'Name: $name\nEmail: $email\nScope: ${selectedScopes.join(', ')}\n\nMessage:\n$message',
        }),
      );

      final opened = await _openDraft(emailUri);
      if (opened) {
        AnalyticsService.logEvent('contact_email_draft_opened', {});
      } else {
        launchError.value = 'No email app opened. Your draft is still here.';
      }
    } catch (_) {
      launchError.value =
          'Could not open your email app. Your draft is still here.';
    } finally {
      _setSending(false);
    }
  }

  @override
  void onInit() {
    super.onInit();
    nameController.addListener(() => nameError.value = null);
    emailController.addListener(() => emailError.value = null);
    messageController.addListener(() => messageError.value = null);
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    messageController.dispose();
    super.onClose();
  }
}
