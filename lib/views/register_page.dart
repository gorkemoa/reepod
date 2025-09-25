import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/logger_util.dart';
import '../viewmodels/auth_view_model.dart';
import '../routes/app_routes.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _policy = true;
  bool _kvkk = true;

  // Basic Auth bilgilerinin nereden geleceği projeye göre ayarlanabilir
  // Şimdilik demo amaçlı parametre olarak alacağız.
  // Basic Auth bilgileri .env'den okunur; UI'da gösterilmeyecek

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'REEPOD',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFFE50914),
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Hesap Oluştur',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _firstNameController,
                                decoration: const InputDecoration(
                                  labelText: 'Ad',
                                  hintText: 'Adınız',
                                ),
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty)
                                    return 'Ad zorunlu';
                                  if (v.trim().length < 2)
                                    return 'Geçerli bir ad girin';
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _lastNameController,
                                decoration: const InputDecoration(
                                  labelText: 'Soyad',
                                  hintText: 'Soyadınız',
                                ),
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty)
                                    return 'Soyad zorunlu';
                                  if (v.trim().length < 2)
                                    return 'Geçerli bir soyad girin';
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'E-posta',
                            hintText: 'ornek@mail.com',
                          ),
                          validator: (v) {
                            final value = v?.trim() ?? '';
                            final emailRegex = RegExp(
                              r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                            );
                            if (value.isEmpty) return 'E-posta zorunlu';
                            if (!emailRegex.hasMatch(value))
                              return 'Geçerli bir e-posta girin';
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        // Telefon alanı kaldırıldı
                        TextFormField(
                          controller: _passwordController,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Şifre',
                            hintText: 'En az 6 karakter',
                          ),
                          validator: (v) {
                            final value = v ?? '';
                            if (value.isEmpty) return 'Şifre zorunlu';
                            if (value.length < 6)
                              return 'Şifre en az 6 karakter olmalı';
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: CheckboxListTile(
                                value: _policy,
                                onChanged: (val) =>
                                    setState(() => _policy = val ?? false),
                                title: const Text(
                                  'Kullanım koşullarını kabul ediyorum',
                                ),
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: CheckboxListTile(
                                value: _kvkk,
                                onChanged: (val) =>
                                    setState(() => _kvkk = val ?? false),
                                title: const Text('KVKK metnini onaylıyorum'),
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ],
                        ),
                        // Basic Auth alanları kaldırıldı
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.person_add_alt_1),
                            label: vm.isLoading
                                ? const Text('Gönderiliyor...')
                                : const Text('Kayıt Ol'),
                            onPressed: vm.isLoading ? null : _onSubmit,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (vm.errorMessage != null) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.red.withOpacity(0.3),
                              ),
                            ),
                            child: Text(
                              vm.errorMessage!,
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ],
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

  Future<void> _onSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    final vm = context.read<AuthViewModel>();

    final res = await vm.register(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      policy: _policy,
      kvkk: _kvkk,
    );

    if (res != null && res.success) {
      LoggerUtil.info('Kayıt başarılı: ${res.successMessage ?? ''}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res.successMessage ?? 'Kayıt başarılı')),
        );
        // Doğrulama sayfasına yönlendir
        final data = res.data;
        AppRoutes.goVerify(
          context,
          email: _emailController.text.trim(),
          codeToken: data.codeToken,
          userId: data.userId,
          userToken: data.userToken,
        );
      }
    } else if (vm.errorMessage != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(vm.errorMessage!)));
    }
  }
}
