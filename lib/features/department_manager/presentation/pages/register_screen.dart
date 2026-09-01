import 'dart:math';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:company_control/l10n/app_localizations.dart';

import 'data_display_screen.dart';
import '../../../../core/bloc_core/language/language_bloc.dart';
import '../../../../core/bloc_core/language/language_event.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _companyNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();

  bool _isLoading = false;
  bool _isOtpSent = false;
  bool _obscurePassword = true;
  String _generatedOtp = '';

  String? _tempEmail;
  String? _tempPassword;
  String? _tempCompanyName;
  String? _tempPhone;

  // Warm theme color constant
  static const Color _warmPrimary = Color(0xFFD84315);

  void _showMsg(String text, bool success) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(text, style: const TextStyle(fontFamily: 'Cairo')),
      backgroundColor: success ? Colors.teal : Colors.redAccent,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.all(16),
    ));
  }

  Future<void> _sendOtp(AppLocalizations l10n) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      _generatedOtp = (100000 + Random().nextInt(900000)).toString();

      _tempEmail = _emailCtrl.text.trim();
      _tempPassword = _passwordCtrl.text.trim();
      _tempCompanyName = _companyNameCtrl.text.trim();
      _tempPhone = _phoneCtrl.text.trim();

      final url = Uri.parse('https://api.emailjs.com/api/v1.0/email/send');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'service_id': 'service_tnhqk7h',
          'template_id': 'template_kkce16j',
          'user_id': 'Y7NrUUMw-QCzeRFGe',
          'accessToken': 'wj-rq4hG_FxDIA856duHp',
          'template_params': {
            'to_email': _tempEmail,
            'email': _tempEmail,
            'otp_code': _generatedOtp,
            'company_name': _tempCompanyName,
          }
        }),
      );

      if (response.statusCode == 200) {
        _showMsg(l10n.otpSentSuccess, true);
        setState(() {
          _isOtpSent = true;
        });
      } else {
        _showMsg('${l10n.emailSendFailed}${response.body}', false);
      }
    } catch (e) {
      _showMsg('${l10n.connectionError}$e', false);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _verifyOtpAndRegister(AppLocalizations l10n) async {
    if (_otpCtrl.text.trim().isEmpty) {
      _showMsg(l10n.pleaseEnterOtp, false);
      return;
    }

    if (_otpCtrl.text.trim() != _generatedOtp) {
      _showMsg(l10n.incorrectOtp, false);
      return;
    }

    setState(() => _isLoading = true);
    try {
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _tempEmail!,
        password: _tempPassword!,
      );

      String uid = userCredential.user!.uid;
      DocumentReference companyRef = FirebaseFirestore.instance.collection('companies').doc();
      String companyId = companyRef.id;

      await companyRef.set({
        'company_id': companyId,
        'company_name': _tempCompanyName,
        'email': _tempEmail,
        'phone': _tempPhone,
        'admin_uid': uid,
        'is_email_verified': true,
        'created_at': FieldValue.serverTimestamp(),
      });

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('company_id', companyId);

      _showMsg(l10n.registrationSuccess, true);

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const DataDisplayScreen()),
      );
    } on FirebaseAuthException catch (e) {
      String errorMessage = '${l10n.authError}${e.message}';
      if (e.code == 'email-already-in-use') errorMessage = l10n.emailAlreadyInUse;
      else if (e.code == 'weak-password') errorMessage = l10n.weakPassword;
      _showMsg(errorMessage, false);
    } catch (e) {
      _showMsg('${l10n.unexpectedError}$e', false);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  InputDecoration _customInputDecoration(String label, IconData icon, {Widget? suffixIcon}) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: _warmPrimary),
      suffixIcon: suffixIcon,
      labelStyle: const TextStyle(fontFamily: 'Cairo', color: Colors.blueGrey),
      filled: true,
      fillColor: Colors.grey[100],
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: _warmPrimary, width: 1.5)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: _warmPrimary),
        actions: [
          IconButton(
            icon: const Icon(Icons.language, color: _warmPrimary),
            tooltip: l10n.changeLanguage,
            onPressed: () {
              final currentLocale = context.read<LanguageBloc>().state.locale.languageCode;
              final newLocale = currentLocale == 'ar' ? const Locale('en') : const Locale('ar');
              context.read<LanguageBloc>().add(ChangeLanguageEvent(newLocale));
            },
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 450),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 4))],
            ),
            padding: const EdgeInsets.all(32),
            child: !_isOtpSent
                ? Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.registerNewCompany, style: const TextStyle(fontFamily: 'Cairo', fontSize: 22, fontWeight: FontWeight.bold, color: _warmPrimary), textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  Text(l10n.enterCompanyData, style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, color: Colors.blueGrey), textAlign: TextAlign.center),
                  const SizedBox(height: 32),
                  TextFormField(
                    controller: _companyNameCtrl,
                    style: const TextStyle(fontFamily: 'Cairo'),
                    decoration: _customInputDecoration(l10n.companyName, Icons.business),
                    validator: (v) => v!.isEmpty ? l10n.pleaseEnterCompanyName : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(fontFamily: 'Cairo'),
                    decoration: _customInputDecoration(l10n.adminEmail, Icons.email_outlined),
                    validator: (v) => v!.isEmpty || !v.contains('@') ? l10n.invalidEmailError : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passwordCtrl,
                    obscureText: _obscurePassword,
                    style: const TextStyle(fontFamily: 'Cairo'),
                    decoration: _customInputDecoration(
                      l10n.password,
                      Icons.lock_outline,
                      suffixIcon: IconButton(
                        icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.blueGrey),
                        onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                      ),
                    ),
                    validator: (v) => v!.length < 6 ? l10n.passwordMin6Chars : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    style: const TextStyle(fontFamily: 'Cairo'),
                    decoration: _customInputDecoration(l10n.phoneNumberOptional, Icons.phone_outlined),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : () => _sendOtp(l10n),
                      style: ElevatedButton.styleFrom(backgroundColor: _warmPrimary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), elevation: 0),
                      child: _isLoading
                          ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                          : Text(l10n.continueAndSendOtp, style: const TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            )
                : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.mark_email_read_outlined, size: 60, color: _warmPrimary),
                const SizedBox(height: 16),
                Text(l10n.enterOtp, style: const TextStyle(fontFamily: 'Cairo', fontSize: 22, fontWeight: FontWeight.bold, color: _warmPrimary), textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text('${l10n.otpSentTo}${_emailCtrl.text}', style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, color: Colors.blueGrey), textAlign: TextAlign.center),
                const SizedBox(height: 32),
                TextFormField(
                  controller: _otpCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  style: const TextStyle(fontFamily: 'Cairo', fontSize: 20, letterSpacing: 8),
                  textAlign: TextAlign.center,
                  decoration: _customInputDecoration(l10n.enter6DigitOtp, Icons.security),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : () => _verifyOtpAndRegister(l10n),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), elevation: 0),
                    child: _isLoading
                        ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                        : Text(l10n.confirmOtpAndRegister, style: const TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => setState(() => _isOtpSent = false),
                  child: Text(l10n.editEmailOrResend, style: const TextStyle(fontFamily: 'Cairo', color: Colors.blueGrey)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}