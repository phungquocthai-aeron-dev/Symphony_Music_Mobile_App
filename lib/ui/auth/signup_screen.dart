// lib/screens/signup_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:symphony_music_app/services/auth_service.dart';
import 'package:symphony_music_app/ui/auth/custom_text_field.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();

  final _fullnameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _fullnameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmPasswordFocus = FocusNode();

  String? _fullnameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmPasswordError;
  String? _serverError;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fullnameFocus.addListener(() => _validateFullname());
    _emailFocus.addListener(() => _validateEmail());
    _passwordFocus.addListener(() => _validatePassword());
    _confirmPasswordFocus.addListener(() => _validateConfirmPassword());
  }

  void _validateFullname() {
    final value = _fullnameController.text.trim();
    setState(
      () => _fullnameError = value.isEmpty ? 'Vui lòng nhập họ tên' : null,
    );
  }

  void _validateEmail() {
    final value = _emailController.text.trim();
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    setState(() {
      if (value.isEmpty) {
        _emailError = 'Vui lòng nhập email';
      } else if (!emailRegex.hasMatch(value)) {
        _emailError = 'Email không hợp lệ';
      } else {
        _emailError = null;
      }
    });
  }

  void _validatePassword() {
    final value = _passwordController.text;
    setState(() {
      _passwordError = value.isEmpty
          ? 'Vui lòng nhập mật khẩu'
          : value.length <= 7
          ? 'Mật khẩu phải ít nhất 8 ký tự'
          : null;
    });
  }

  void _validateConfirmPassword() {
    final confirm = _confirmPasswordController.text;
    final password = _passwordController.text;
    setState(
      () => _confirmPasswordError = confirm != password
          ? 'Mật khẩu không khớp'
          : null,
    );
  }

  @override
  void dispose() {
    _fullnameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _fullnameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmPasswordFocus.dispose();
    super.dispose();
  }

  Future<void> _handleSignup() async {
    _serverError = "";
    _validateFullname();
    _validateEmail();
    _validatePassword();
    _validateConfirmPassword();

    if (_fullnameError != null ||
        _emailError != null ||
        _passwordError != null ||
        _confirmPasswordError != null)
      return;

    setState(() {
      _isLoading = true;
      _serverError = null;
    });

    try {
      await _authService.signup(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        fullname: _fullnameController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đăng ký thành công! Vui lòng đăng nhập.'),
          backgroundColor: Colors.green,
        ),
      );

      context.goNamed("login");
    } catch (e) {
      setState(
        () => _serverError = e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 120),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/other_images/app_icon.png',
                    width: 60,
                    height: 60,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    'Đăng Ký',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Vui lòng nhập các thông tin bên dưới',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),

              CustomTextField(
                controller: _fullnameController,
                focusNode: _fullnameFocus,
                hint: 'Họ tên',
                prefixIcon: const Icon(
                  Icons.person_outline,
                  color: Colors.grey,
                ),
                errorText: _fullnameError,
                onChanged: _validateFullname,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _emailController,
                focusNode: _emailFocus,
                hint: 'Email',
                prefixIcon: const Icon(
                  Icons.email_outlined,
                  color: Colors.grey,
                ),
                errorText: _emailError,
                keyboardType: TextInputType.emailAddress,
                onChanged: _validateEmail,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _passwordController,
                focusNode: _passwordFocus,
                hint: 'Mật khẩu',
                prefixIcon: const Icon(Icons.lock_outline, color: Colors.grey),
                errorText: _passwordError,
                isPassword: true,
                onChanged: _validatePassword,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _confirmPasswordController,
                focusNode: _confirmPasswordFocus,
                hint: 'Nhập lại mật khẩu',
                prefixIcon: const Icon(Icons.lock_outline, color: Colors.grey),
                errorText: _confirmPasswordError,
                isPassword: true,
                onChanged: _validateConfirmPassword,
              ),
              const SizedBox(height: 24),

              if (_serverError != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    _serverError!,
                    style: const TextStyle(color: Colors.redAccent),
                    textAlign: TextAlign.center,
                  ),
                ),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleSignup,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Đăng ký',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Đã có tài khoản? ",
                    style: TextStyle(color: Colors.grey),
                  ),
                  TextButton(
                    onPressed: _isLoading
                        ? null
                        : () => context.goNamed('login'),
                    child: const Text(
                      'Đăng nhập',
                      style: TextStyle(color: Colors.blue),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
