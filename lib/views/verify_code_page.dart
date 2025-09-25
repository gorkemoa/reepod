import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../utils/logger_util.dart';
import '../routes/app_routes.dart';

class VerifyCodePage extends StatefulWidget {
  final String email;
  final String? codeToken;
  final int? userId;
  final String? userToken;

  const VerifyCodePage({
    super.key,
    required this.email,
    this.codeToken,
    this.userId,
    this.userToken,
  });

  @override
  State<VerifyCodePage> createState() => _VerifyCodePageState();
}

class _VerifyCodePageState extends State<VerifyCodePage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      appBar: AppBar(title: const Text('Doğrulama')),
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
                    'E-postanı doğrula',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.email,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 24),
                  if (widget.codeToken != null && widget.codeToken!.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: Text(
                        'Kod referansı: ${widget.codeToken}',
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  Form(
                    key: _formKey,
                    child: TextFormField(
                      controller: _codeController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Doğrulama Kodu',
                        hintText: 'E-postana gelen kod',
                      ),
                      validator: (v) {
                        final value = v?.trim() ?? '';
                        if (value.isEmpty) return 'Kod zorunlu';
                        if (value.length < 4) return 'Geçerli bir kod girin';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _onVerify,
                      child: const Text('Doğrula'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Kodu tekrar gönder kaldırıldı
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _onVerify() async {
    if (!_formKey.currentState!.validate()) return;
    final code = _codeController.text.trim();
    final token = widget.codeToken ?? '';
    if (token.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Geçersiz kod bilgisi')));
      return;
    }

    try {
      final res = await AuthService.verifyCode(code: code, codeToken: token);
      final success = (res['success'] == true);
      if (success) {
        LoggerUtil.info('Kod doğrulama başarılı');
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Doğrulama başarılı')));
          AppRoutes.goLogin(context);
        }
      } else {
        final message =
            (res['message'] ?? res['error'] ?? 'Doğrulama başarısız')
                .toString();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      }
    } on AuthException catch (e) {
      LoggerUtil.error('Kod doğrulama hata: ${e.message}');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      LoggerUtil.error('Kod doğrulama beklenmedik hata: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Beklenmedik hata')));
    }
  }

  Future<void> _onResend() async {
    final userToken = widget.userToken;
    if (userToken == null || userToken.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kullanıcı anahtarı bulunamadı')),
      );
      return;
    }

    try {
      final res = await AuthService.againSendCode(userToken: userToken);
      final success = (res['success'] == true);
      if (success) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Kod tekrar gönderildi')));
      } else {
        final message = (res['message'] ?? res['error'] ?? 'İşlem başarısız')
            .toString();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      }
    } on AuthException catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Beklenmedik hata')));
    }
  }
}
