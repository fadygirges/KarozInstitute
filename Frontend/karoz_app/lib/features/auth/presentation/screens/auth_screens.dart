// ============================================================
// features/auth/presentation/screens/auth_screens.dart
// Splash + Login (هاتف فقط) + Register (تحقق قوي) + Pending
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/language_provider.dart';

// ════════════════════════════════════════════════════════════
// SPLASH SCREEN
// ════════════════════════════════════════════════════════════
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade, _scale;

  @override
  void initState() {
    super.initState();
    _ctrl  = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
    _fade  = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeIn));
    _scale = Tween<double>(begin: 0.7, end: 1).animate(CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut));
    _ctrl.forward();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    await Future.delayed(const Duration(milliseconds: 2400));
    if (!mounted) return;
    final auth = context.read<AuthProvider>();
    final ok   = await auth.tryAutoLogin();
    if (!mounted) return;
    if (!ok) { Navigator.pushReplacementNamed(context, '/login'); return; }
    _navigate(auth);
  }

  void _navigate(AuthProvider auth) {
    if (auth.isSuperAdmin) {
      Navigator.pushReplacementNamed(context, '/super-dashboard');
    } else if (auth.isAdmin) {
      Navigator.pushReplacementNamed(context, '/admin-dashboard');
    } else if (auth.isStudent) {
      Navigator.pushReplacementNamed(context, '/student-dashboard');
    } else {
      Navigator.pushReplacementNamed(context, '/pending');
    }
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final l = context.watch<LanguageProvider>().locale.languageCode;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppGradients.splashGradient),
        child: Center(
          child: AnimatedBuilder(
            animation: _ctrl,
            builder: (_, __) => Opacity(
              opacity: _fade.value,
              child: Transform.scale(
                scale: _scale.value,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                    width: 130, height: 130,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.gold, width: 3),
                      gradient: const RadialGradient(
                          colors: [Color(0xFF1A3066), AppColors.darkBlue]),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10.0), //
                      child: Image.asset(
                        'assets/image/karoz1.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(AppStrings.get(AppStrings.appName, l),
                      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold,
                          color: AppColors.gold, letterSpacing: 1.5)),
                  const SizedBox(height: 8),
                  Text(AppStrings.get(AppStrings.appSubtitle, l),
                      style: const TextStyle(fontSize: 16, color: AppColors.offWhite)),
                  const SizedBox(height: 50),
                  SizedBox(width: 40, height: 40,
                      child: CircularProgressIndicator(
                          color: AppColors.gold, strokeWidth: 2.5, value: _ctrl.value)),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════
// LOGIN SCREEN - رقم هاتف + كلمة مرور فقط (طول الشاشة كاملة)
// ════════════════════════════════════════════════════════════
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey     = GlobalKey<FormState>();
  final _phoneCtrl   = TextEditingController();
  final _passCtrl    = TextEditingController();
  bool  _obscure     = true;

  @override
  void dispose() { _phoneCtrl.dispose(); _passCtrl.dispose(); super.dispose(); }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok   = await auth.login(_phoneCtrl.text.trim(), _passCtrl.text);
    if (!mounted) return;
    if (!ok) {
      _showSnack(auth.error ?? AppStrings.get(AppStrings.loginFailed, context.read<LanguageProvider>().locale.languageCode), isError: true);
      return;
    }
    if (auth.isSuperAdmin) {
      Navigator.pushReplacementNamed(context, '/super-dashboard');
    } else if (auth.isAdmin) {
      Navigator.pushReplacementNamed(context, '/admin-dashboard');
    } else if (auth.isStudent) {
      Navigator.pushReplacementNamed(context, '/student-dashboard');
    } else {
      Navigator.pushReplacementNamed(context, '/pending');
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? AppColors.error : AppColors.success,
      behavior: SnackBarBehavior.floating,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final l    = lang.locale.languageCode;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppGradients.splashGradient),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const ClampingScrollPhysics(), // يجعل التمرير متوافق وسلس بدون قفزات
                child: ConstrainedBox(
                  // يجبر المحتوى على التمدد ليأخذ كامل الارتفاع المتاح كحد أدنى
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween, // يوزع المحتوى العلوي عن النص السفلي
                      children: [
                        // الجزء العلوي: اللوجو والفورم
                        Column(
                          children: [
                            Align(
                              alignment: lang.isArabic ? Alignment.topLeft : Alignment.topRight,
                              child: _LangBtn(lang: lang),
                            ),
                            const SizedBox(height: 20),

                            // Logo
                            Container(
                              width: 88, height: 88,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.gold, width: 2),
                                color: AppColors.mediumBlue,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(5.0),
                                child: Image.asset(
                                  'assets/image/karoz1.png',
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              AppStrings.get(AppStrings.appName, l),
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.gold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              AppStrings.get(AppStrings.login, l),
                              style: const TextStyle(fontSize: 14, color: AppColors.offWhite),
                            ),
                            const SizedBox(height: 28),

                            // Card Form
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.18),
                                    blurRadius: 20,
                                    offset: const Offset(0, 10),
                                  )
                                ],
                              ),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    // رقم الهاتف
                                    TextFormField(
                                      controller: _phoneCtrl,
                                      keyboardType: TextInputType.phone,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                        LengthLimitingTextInputFormatter(11)
                                      ],
                                      decoration: InputDecoration(
                                        labelText: AppStrings.get(AppStrings.phone, l),
                                        hintText: '01xxxxxxxxx',
                                        prefixIcon: const Icon(Icons.phone_outlined),
                                      ),
                                      validator: (v) {
                                        if (v == null || v.isEmpty) {
                                          return AppStrings.get(AppStrings.enterPhone, l);
                                        }
                                        return AuthProvider.validatePhone(v);
                                      },
                                    ),
                                    const SizedBox(height: 14),

                                    // كلمة المرور
                                    TextFormField(
                                      controller: _passCtrl,
                                      obscureText: _obscure,
                                      decoration: InputDecoration(
                                        labelText: AppStrings.get(AppStrings.password, l),
                                        prefixIcon: const Icon(Icons.lock_outline),
                                        suffixIcon: IconButton(
                                          icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                                          onPressed: () => setState(() => _obscure = !_obscure),
                                        ),
                                      ),
                                      validator: (v) {
                                        if (v == null || v.isEmpty) {
                                          return AppStrings.get(AppStrings.enterPassword, l);
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 24),

                                    // زر دخول
                                    Consumer<AuthProvider>(
                                      builder: (_, a, __) => SizedBox(
                                        height: 50,
                                        child: ElevatedButton(
                                          onPressed: a.isLoading ? null : _login,
                                          child: a.isLoading
                                              ? const SizedBox(
                                            width: 22, height: 22,
                                            child: CircularProgressIndicator(color: AppColors.darkBlue, strokeWidth: 2.5),
                                          )
                                              : Text(
                                            AppStrings.get(AppStrings.enterNow, l),
                                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 14),

                                    // رابط التسجيل
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(AppStrings.get(AppStrings.noAccount, l), style: const TextStyle(color: AppColors.grey, fontSize: 13)),
                                        GestureDetector(
                                          onTap: () => Navigator.pushNamed(context, '/register'),
                                          child: Text(
                                            AppStrings.get(AppStrings.registerHere, l),
                                            style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold, fontSize: 13),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),

                        // الجزء السفلي: نص الإهداء (سيكون دائماً في قاع الشاشة المتاحة)
                        Padding(
                          padding: const EdgeInsets.only(top: 24),
                          child: Text(
                            AppStrings.get(AppStrings.dedication, l),
                            style: const TextStyle(color: AppColors.gold, fontSize: 12),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════
// REGISTER SCREEN - تحقق قوي من الهاتف وكلمة المرور (طول الشاشة كاملة)
// ════════════════════════════════════════════════════════════
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey       = GlobalKey<FormState>();
  final _nameCtrl      = TextEditingController();
  final _phoneCtrl     = TextEditingController();
  final _codeCtrl      = TextEditingController();
  final _passCtrl      = TextEditingController();
  final _confirmCtrl   = TextEditingController();
  bool  _obscurePass   = true;
  bool  _obscureConf   = true;

  double _passStrength  = 0;
  String _passStrengthLabel = '';
  Color  _passStrengthColor = AppColors.error;

  void _checkPassStrength(String val) {
    double strength = 0;
    if (val.length >= 8) strength += 0.25;
    if (val.contains(RegExp(r'[a-z]'))) strength += 0.25;
    if (val.contains(RegExp(r'[A-Z]'))) strength += 0.25;
    if (val.contains(RegExp(r'[0-9]'))) strength += 0.25;

    String label;
    Color  color;
    if (strength <= 0.25) { label = 'ضعيفة جداً'; color = AppColors.error; }
    else if (strength <= 0.5) { label = 'ضعيفة'; color = AppColors.warning; }
    else if (strength <= 0.75) { label = 'متوسطة'; color = Colors.orange; }
    else { label = 'قوية'; color = AppColors.success; }

    setState(() {
      _passStrength      = strength;
      _passStrengthLabel = label;
      _passStrengthColor = color;
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _phoneCtrl.dispose(); _codeCtrl.dispose();
    _passCtrl.dispose(); _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok   = await auth.register(
      fullName:    _nameCtrl.text.trim(),
      phone:       _phoneCtrl.text.trim(),
      password:    _passCtrl.text,
      studentCode: _codeCtrl.text.trim().isEmpty ? null : _codeCtrl.text.trim(),
    );
    if (!mounted) return;
    if (ok) {
      Navigator.pushReplacementNamed(context, '/pending');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(auth.error ?? AppStrings.get(AppStrings.registerFailed, context.read<LanguageProvider>().locale.languageCode)),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final l    = lang.locale.languageCode;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppGradients.splashGradient),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const ClampingScrollPhysics(), // تجربة تمرير سلسة
                child: ConstrainedBox(
                  // يجبر المحتوى على أخذ الطول الكامل للشاشة المتاحة كحد أدنى
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween, // يوزع العناصر على كامل الارتفاع المتاح
                      children: [
                        Column(
                          children: [
                            // Header
                            Row(children: [
                              IconButton(
                                icon: const Icon(Icons.arrow_back_ios, color: AppColors.gold),
                                onPressed: () => Navigator.pop(context),
                              ),
                              const Spacer(),
                              _LangBtn(lang: lang),
                            ]),
                            const SizedBox(height: 6),
                            Container(
                              width: 64, height: 64,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.gold, width: 2),
                                color: AppColors.mediumBlue,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(3.0),
                                child: Image.asset(
                                  'assets/image/karoz1.png',
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              AppStrings.get(AppStrings.appName, l),
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.gold),
                            ),
                            Text(
                              AppStrings.get(AppStrings.register, l),
                              style: const TextStyle(fontSize: 13, color: AppColors.offWhite),
                            ),
                            const SizedBox(height: 16),

                            // Card Form
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.18),
                                    blurRadius: 20,
                                    offset: const Offset(0, 10),
                                  )
                                ],
                              ),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    // الاسم
                                    _field(_nameCtrl, AppStrings.get(AppStrings.fullName, l), Icons.person_outline,
                                        validator: (v) => (v?.trim().isEmpty ?? true)
                                            ? AppStrings.get(AppStrings.enterFullName, l) : null),
                                    const SizedBox(height: 10),

                                    // رقم الهاتف
                                    TextFormField(
                                      controller: _phoneCtrl,
                                      keyboardType: TextInputType.phone,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                        LengthLimitingTextInputFormatter(11)
                                      ],
                                      decoration: InputDecoration(
                                        labelText: AppStrings.get(AppStrings.phone, l),
                                        hintText: '01xxxxxxxxx',
                                        prefixIcon: const Icon(Icons.phone_outlined),
                                        helperText: l == 'ar'
                                            ? 'يجب أن يبدأ بـ 010 أو 011 أو 012 أو 015'
                                            : 'Must start with 010, 011, 012, or 015',
                                        helperStyle: const TextStyle(fontSize: 11),
                                      ),
                                      validator: (v) {
                                        if (v == null || v.isEmpty) {
                                          return AppStrings.get(AppStrings.enterPhone, l);
                                        }
                                        return AuthProvider.validatePhone(v);
                                      },
                                    ),
                                    const SizedBox(height: 10),

                                    // الكود (اختياري)
                                    _field(_codeCtrl, AppStrings.get(AppStrings.studentCode, l), Icons.badge_outlined),
                                    const SizedBox(height: 10),

                                    // تنبيه
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: AppColors.gold.withOpacity(0.08),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(color: AppColors.gold.withOpacity(0.3)),
                                      ),
                                      child: Row(children: [
                                        const Icon(Icons.info_outline, color: AppColors.gold, size: 18),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            l == 'ar'
                                                ? 'ستُحدَّد سنتك الدراسية من قِبَل الأدمن بعد المراجعة'
                                                : 'Your study year will be assigned by the admin after review',
                                            style: const TextStyle(fontSize: 11, color: AppColors.darkBlue),
                                          ),
                                        ),
                                      ]),
                                    ),
                                    const SizedBox(height: 10),

                                    // كلمة المرور
                                    TextFormField(
                                      controller: _passCtrl,
                                      obscureText: _obscurePass,
                                      onChanged: _checkPassStrength,
                                      decoration: InputDecoration(
                                        labelText: AppStrings.get(AppStrings.password, l),
                                        prefixIcon: const Icon(Icons.lock_outline),
                                        suffixIcon: IconButton(
                                          icon: Icon(_obscurePass ? Icons.visibility_off : Icons.visibility),
                                          onPressed: () => setState(() => _obscurePass = !_obscurePass),
                                        ),
                                        helperText: l == 'ar'
                                            ? '8 أحرف على الأقل، تحتوي حروف وأرقام'
                                            : 'Min 8 chars, include letters and numbers',
                                        helperStyle: const TextStyle(fontSize: 11),
                                      ),
                                      validator: (v) {
                                        if (v == null || v.isEmpty) {
                                          return AppStrings.get(AppStrings.enterPassword, l);
                                        }
                                        return AuthProvider.validatePassword(v);
                                      },
                                    ),

                                    if (_passCtrl.text.isNotEmpty) ...[
                                      const SizedBox(height: 6),
                                      Row(children: [
                                        Expanded(
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(4),
                                            child: LinearProgressIndicator(
                                              value: _passStrength,
                                              backgroundColor: AppColors.lightGrey,
                                              color: _passStrengthColor,
                                              minHeight: 5,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(_passStrengthLabel,
                                            style: TextStyle(fontSize: 11, color: _passStrengthColor, fontWeight: FontWeight.w600)),
                                      ]),
                                    ],
                                    const SizedBox(height: 10),

                                    // تأكيد كلمة المرور
                                    TextFormField(
                                      controller: _confirmCtrl,
                                      obscureText: _obscureConf,
                                      decoration: InputDecoration(
                                        labelText: l == 'ar' ? 'تأكيد كلمة المرور' : 'Confirm Password',
                                        prefixIcon: const Icon(Icons.lock_outline),
                                        suffixIcon: IconButton(
                                          icon: Icon(_obscureConf ? Icons.visibility_off : Icons.visibility),
                                          onPressed: () => setState(() => _obscureConf = !_obscureConf),
                                        ),
                                      ),
                                      validator: (v) {
                                        if (v != _passCtrl.text) {
                                          return l == 'ar' ? 'كلمة المرور غير متطابقة' : 'Passwords do not match';
                                        }
                                        return null;
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),

                        // زر التسجيل ورابط الدخول في أسفل الـ Column
                        Padding(
                          padding: const EdgeInsets.only(top: 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Consumer<AuthProvider>(
                                builder: (_, a, __) => SizedBox(
                                  height: 50,
                                  child: ElevatedButton(
                                    onPressed: a.isLoading ? null : _register,
                                    child: a.isLoading
                                        ? const SizedBox(
                                      width: 22, height: 22,
                                      child: CircularProgressIndicator(color: AppColors.darkBlue, strokeWidth: 2.5),
                                    )
                                        : Text(
                                      AppStrings.get(AppStrings.registerNow, l),
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(AppStrings.get(AppStrings.alreadyHaveAccount, l), style: const TextStyle(color: AppColors.grey, fontSize: 13)),
                                  GestureDetector(
                                    onTap: () => Navigator.pop(context),
                                    child: Text(
                                      AppStrings.get(AppStrings.loginHere, l),
                                      style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController ctrl, String label, IconData icon, {String? Function(String?)? validator}) {
    return TextFormField(
      controller: ctrl,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
      validator: validator,
    );
  }
}
// ════════════════════════════════════════════════════════════
// PENDING SCREEN - انتظار موافقة الأدمن
// ════════════════════════════════════════════════════════════
class PendingScreen extends StatelessWidget {
  const PendingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final l = lang.locale.languageCode;
    final auth = context.read<AuthProvider>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppGradients.splashGradient),
        child: SafeArea(
          // ✅ SingleChildScrollView يمنع overflow على الشاشات الصغيرة
          // بدلاً من Spacer() داخل Column ثابت بدون تمرير
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height -
                    MediaQuery.of(context).padding.top -
                    MediaQuery.of(context).padding.bottom -
                    48,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    children: [
                      // ✅ زر رجوع + زر اللغة في صف واحد
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _BackBtn(),
                          _LangBtn(lang: lang),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Icon
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.gold, width: 3),
                          color: AppColors.mediumBlue,
                        ),
                        child: const Icon(Icons.hourglass_top_rounded,
                            size: 50, color: AppColors.gold),
                      ),
                      const SizedBox(height: 24),

                      // Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withOpacity(0.18),
                                blurRadius: 20,
                                offset: const Offset(0, 8)),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircleAvatar(
                              backgroundColor: AppColors.darkBlue.withOpacity(0.1),
                              radius: 30,
                              child: Text(
                                auth.currentUser?.fullName.isNotEmpty == true
                                    ? auth.currentUser!.fullName[0].toUpperCase()
                                    : '؟',
                                style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.darkBlue),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              auth.currentUser?.fullName ?? '',
                              style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.darkBlue),
                              textAlign: TextAlign.center,
                            ),
                            Text(
                              auth.currentUser?.phone ?? '',
                              style: const TextStyle(fontSize: 13, color: AppColors.grey),
                            ),
                            const SizedBox(height: 18),

                            const Icon(Icons.pending_actions,
                                color: AppColors.warning, size: 40),
                            const SizedBox(height: 10),
                            Text(
                              AppStrings.get(AppStrings.pendingTitle, l),
                              style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.darkBlue),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              AppStrings.get(AppStrings.pendingBody, l),
                              style: const TextStyle(
                                  fontSize: 13, color: AppColors.grey, height: 1.6),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 18),

                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.offWhite,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColors.lightGrey),
                              ),
                              child: Column(
                                children: [
                                  _StatusRow(Icons.check_circle, AppColors.success,
                                      AppStrings.get(AppStrings.dataReceived, l)),
                                  const SizedBox(height: 6),
                                  _StatusRow(Icons.schedule, AppColors.warning,
                                      AppStrings.get(AppStrings.awaitingApproval, l)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // ✅ زر تسجيل الخروج في أسفل الصفحة بدون Spacer ثابت
                  Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.logout, color: AppColors.gold),
                        label: Text(AppStrings.get(AppStrings.logout, l),
                            style: const TextStyle(color: AppColors.gold)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.gold, width: 1.5),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () async {
                          await auth.logout();
                          if (context.mounted) {
                            Navigator.pushReplacementNamed(context, '/login');
                          }
                        },
                      ),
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

// ── زر الرجوع لشاشة تسجيل الدخول ───────────────────────────
class _BackBtn extends StatelessWidget {
  const _BackBtn();

  @override
  Widget build(BuildContext context) {
    final l = context.watch<LanguageProvider>().locale.languageCode;
    return GestureDetector(
      onTap: () => Navigator.pushNamedAndRemoveUntil(
          context, '/login', (route) => false),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.gold, width: 1.5),
          borderRadius: BorderRadius.circular(20),
          color: AppColors.gold.withOpacity(0.1),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.arrow_back, color: AppColors.gold, size: 15),
          const SizedBox(width: 5),
          Text(AppStrings.get(AppStrings.back, l),
              style: const TextStyle(
                  color: AppColors.gold, fontWeight: FontWeight.bold, fontSize: 12)),
        ]),
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  const _StatusRow(this.icon, this.color, this.label);

  @override
  Widget build(BuildContext context) => Row(children: [
    Icon(icon, color: color, size: 16),
    const SizedBox(width: 8),
    Text(label, style: TextStyle(fontSize: 12, color: color,
        fontWeight: FontWeight.w500)),
  ]);
}

// ── Language Toggle ────────────────────────────────────────
class _LangBtn extends StatelessWidget {
  final LanguageProvider lang;
  const _LangBtn({required this.lang});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => lang.toggleLanguage(),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.gold, width: 1.5),
        borderRadius: BorderRadius.circular(20),
        color: AppColors.gold.withOpacity(0.1),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.language, color: AppColors.gold, size: 15),
        const SizedBox(width: 5),
        Text(AppStrings.get(AppStrings.language, lang.locale.languageCode),
            style: const TextStyle(color: AppColors.gold,
                fontWeight: FontWeight.bold, fontSize: 12)),
      ]),
    ),
  );
}
