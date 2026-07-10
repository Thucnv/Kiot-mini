import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kiotpro_pos/presentation/auth/auth_provider.dart';
import 'package:kiotpro_pos/presentation/auth/auth_notifier.dart';
import 'package:kiotpro_pos/presentation/auth/register_screen.dart';
import 'package:kiotpro_pos/presentation/profile/profile_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> with AutomaticKeepAliveClientMixin {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  final bool _isCreateShopDialogShowing = false;
  String? _lastError;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _prefillLastLoginPhone();
  }

  Future<void> _prefillLastLoginPhone() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastPhone = prefs.getString(AuthNotifier.lastLoginPhoneKey);
      if (lastPhone == null || lastPhone.trim().isEmpty) return;
      if (!mounted) return;
      if (_phoneController.text.trim().isNotEmpty) return;
      setState(() {
        _phoneController.text = lastPhone;
      });
    } catch (_) {
      // ignore
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final phone = _phoneController.text.trim();
    final password = _passwordController.text.trim();

    if (phone.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập đầy đủ thông tin')),
      );
      return;
    }

    final success = await ref.read(authNotifierProvider.notifier).login(phone, password);

    if (!success && mounted) {
      final error = ref.read(authNotifierProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error ?? 'Đăng nhập thất bại')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final authState = ref.watch(authNotifierProvider);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isKeyboardOpen = bottomInset > 0;

    // Show SnackBar when error changes
    if (authState.error != null && authState.error != _lastError) {
      _lastError = authState.error;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(authState.error!)),
          );
        }
      });
    }

    // Show create shop confirm dialog
    if (authState.showCreateShopConfirm && !_isCreateShopDialogShowing && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _showCreateShopConfirmDialog();
        }
      });
    }

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Row(
          children: [
            // Left Side: Branding/Illustration
            Expanded(
              flex: 1,
              child: Container(
                color: const Color(0xFF0058A7),
                child: isKeyboardOpen
                    ? SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: _buildBrandingPanel(isKeyboardOpen: true),
                      )
                    : _buildBrandingPanel(isKeyboardOpen: false),
              ),
            ),
            
            // Right Side: Login Form
            Expanded(
              flex: 1,
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(
                    left: 40,
                    right: 40,
                    top: 40,
                    bottom: (bottomInset > 0 ? bottomInset + 40 : 40),
                  ),
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Đăng nhập',
                          style: GoogleFonts.inter(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Chào mừng bạn quay trở lại!',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 32),
                        
                        _buildTextField(
                          controller: _phoneController,
                          label: 'Số điện thoại',
                          hint: 'Nhập số điện thoại của bạn',
                          icon: Icons.phone_android,
                        ),
                        const SizedBox(height: 20),
                        
                        _buildTextField(
                          key: const Key('password_field'),
                          controller: _passwordController,
                          label: 'Mật khẩu',
                          hint: 'Nhập mật khẩu',
                          icon: Icons.lock_outline,
                          isPassword: true,
                          isPasswordVisible: _isPasswordVisible,
                          onTogglePassword: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                        ),
                        
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {},
                            child: Text(
                              'Quên mật khẩu?',
                              style: GoogleFonts.inter(
                                color: const Color(0xFF0058A7),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 32),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: authState.isLoading ? null : () {
                              _handleLogin();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0058A7),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              elevation: 0,
                            ),
                            child: authState.isLoading
                                ? const CircularProgressIndicator(color: Colors.white)
                                : Text(
                                    'Đăng nhập',
                                    style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700),
                                  ),
                          ),
                        ),
                        
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Chưa có tài khoản? ',
                              style: GoogleFonts.inter(color: const Color(0xFF64748B)),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const RegisterScreen()),
                                );
                              },
                              child: Text(
                                'Đăng ký ngay',
                                style: GoogleFonts.inter(
                                  color: const Color(0xFF0058A7),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    Key? key,
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    bool isPasswordVisible = false,
    VoidCallback? onTogglePassword,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1E293B),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          key: key,
          controller: controller,
          obscureText: isPassword && !isPasswordVisible,
          onChanged: controller == _phoneController ? (value) {
            _savePhoneInput(value);
          } : null,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, size: 20, color: const Color(0xFF64748B)),
            suffixIcon: isPassword
                ? IconButton(
                    icon: Icon(
                      isPasswordVisible ? Icons.visibility_off : Icons.visibility,
                      size: 20,
                      color: const Color(0xFF64748B),
                    ),
                    onPressed: onTogglePassword,
                  )
                : null,
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF0058A7), width: 2),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _savePhoneInput(String phone) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AuthNotifier.lastLoginPhoneKey, phone);
    } catch (_) {
    }
  }

  void _showCreateShopConfirmDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          'Tạo cửa hàng mới',
          style: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1E293B),
          ),
        ),
        content: Text(
          'Không tìm thấy bản backup nào. Sẽ tạo cửa hàng mới với số điện thoại ${_phoneController.text.trim()}. Đồng ý?',
          style: GoogleFonts.inter(
            fontSize: 14,
            color: const Color(0xFF64748B),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await ref.read(authNotifierProvider.notifier).cancelCreateShop();
            },
            child: Text(
              'Hủy',
              style: GoogleFonts.inter(
                color: const Color(0xFF64748B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              final phone = _phoneController.text.trim();
              if (phone.isNotEmpty) {
                final success = await ref.read(authNotifierProvider.notifier).confirmCreateShop(phone);
                if (success && mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const ProfileScreen()),
                    (_) => false,
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0058A7),
              foregroundColor: Colors.white,
            ),
            child: Text(
              'Đồng ý',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBrandingPanel({required bool isKeyboardOpen}) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.store_rounded, size: isKeyboardOpen ? 72 : 100, color: Colors.white),
        SizedBox(height: isKeyboardOpen ? 16 : 24),
        Text(
          'KiotPro POS',
          style: GoogleFonts.inter(
            fontSize: isKeyboardOpen ? 26 : 32,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
        SizedBox(height: isKeyboardOpen ? 8 : 12),
        Text(
          'Giải pháp quản lý bán hàng chuyên nghiệp',
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            fontSize: isKeyboardOpen ? 14 : 16,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }
}
