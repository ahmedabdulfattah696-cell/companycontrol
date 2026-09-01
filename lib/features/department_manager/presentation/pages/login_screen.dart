import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'data_display_screen.dart';
import 'register_screen.dart';
import '../../../../core/bloc_core/language/language_bloc.dart';
import '../../../../core/bloc_core/language/language_event.dart';
import 'package:company_control/l10n/app_localizations.dart'; // استدعاء ملف الترجمة

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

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

  Future<void> _loginCompany() async {
    if (!_formKey.currentState!.validate()) return;

    // استدعاء متغير الترجمة لاستخدامه في رسائل الخطأ داخل الدالة
    final l10n = AppLocalizations.of(context)!;

    setState(() => _isLoading = true);
    try {
      UserCredential userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text.trim(),
      );

      String uid = userCredential.user!.uid;

      QuerySnapshot companyQuery = await FirebaseFirestore.instance
          .collection('companies')
          .where('admin_uid', isEqualTo: uid)
          .limit(1)
          .get();

      if (companyQuery.docs.isEmpty) {
        _showMsg(l10n.noCompanyFoundError, false);
        return;
      }

      var companyData = companyQuery.docs.first.data() as Map<String, dynamic>;
      final companyIdRaw = companyData['company_id'];
      if (companyIdRaw == null || (companyIdRaw is String && companyIdRaw.isEmpty)) {
        _showMsg(l10n.noCompanyFoundError, false);
        return;
      }

      final companyId = companyIdRaw.toString();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('company_id', companyId);

      _showMsg(l10n.loginSuccess, true);

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const DataDisplayScreen()),
      );
    } on FirebaseAuthException catch (e) {
      String message = l10n.loginFailed;
      if (e.code == 'user-not-found') {
        message = l10n.userNotFoundError;
      } else if (e.code == 'wrong-password') {
        message = l10n.wrongPasswordError;
      } else if (e.code == 'invalid-email') {
        message = l10n.invalidEmailError;
      }
      _showMsg(message, false);
    } catch (e) {
      _showMsg('${l10n.genericError}$e', false);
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
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _warmPrimary, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }

  @override
  Widget build(BuildContext context) {
    // تعريف متغير الترجمة لربطه بعناصر واجهة المستخدم
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.language, color: _warmPrimary),
            tooltip: l10n.changeLanguage, // استخدام الترجمة الديناميكية هنا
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
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.all(32),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.business_center_rounded,
                    size: 60,
                    color: _warmPrimary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.loginTitle, // استدعاء العنوان
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: _warmPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.loginSubtitle, // استدعاء الوصف
                    style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, color: Colors.blueGrey),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(fontFamily: 'Cairo'),
                    decoration: _customInputDecoration(l10n.email, Icons.email_outlined), // استدعاء البريد
                    validator: (v) => v!.isEmpty || !v.contains('@') ? l10n.invalidEmailError : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passwordCtrl,
                    obscureText: _obscurePassword,
                    style: const TextStyle(fontFamily: 'Cairo'),
                    decoration: _customInputDecoration(
                      l10n.password, // استدعاء كلمة المرور
                      Icons.lock_outline,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          color: Colors.blueGrey,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                    ),
                    validator: (v) => v!.isEmpty ? l10n.emptyPasswordError : null,
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _loginCompany,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _warmPrimary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                      )
                          : Text(
                        l10n.loginButton, // استدعاء زر تسجيل الدخول
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Divider(color: Colors.grey[300], thickness: 1),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const RegisterScreen()),
                      );
                    },
                    child: Text(
                      l10n.noAccountRegisterNow, // استدعاء نص إنشاء الحساب
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        color: _warmPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}