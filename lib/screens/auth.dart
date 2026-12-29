import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets.dart';
import 'shell.dart';

const _kGreenLight = Color(0xFF0F7A43);
const _kGreenDark = Color(0xFF073B1F);
const _kBorder = Color(0xFFDFE7E2);
const _kBorderFocus = Color(0xFF0F7A43);
const _kBorderError = Color(0xFFC62828);
const _kErrorText = Color(0xFFB71C1C);
const _kHint = Color(0xFF8C9690);
const _kTitle = Color(0xFF16211B);
const _kSubtitle = Color(0xFF5D6A63);

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _login = true;
  bool _hide = true;
  bool _submittedOnce = false;
  String? _nameError;
  String? _mobileError;
  String? _passError;

  final _form = GlobalKey<FormState>();
  final _nameFocus = FocusNode();
  final _mobileFocus = FocusNode();
  final _passFocus = FocusNode();

  final _name = TextEditingController();
  final _mobile = TextEditingController();
  final _pass = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameFocus.addListener(() => setState(() {}));
    _mobileFocus.addListener(() => setState(() {}));
    _passFocus.addListener(() => setState(() {}));
  }

  String? _validateName(String value) {
    final v = value.trim();
    if (v.isEmpty) return 'Please enter your full name';
    if (v.length < 2) return 'Name must be at least 2 characters';
    return null;
  }

  String? _validateMobile(String value) {
    final v = value.trim();
    if (v.isEmpty) return 'Enter valid 10-digit mobile';
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(v)) {
      return 'Enter valid 10-digit mobile';
    }
    return null;
  }

  String? _validatePass(String value) {
    if (value.isEmpty) return 'Minimum 8 characters';
    if (value.length < 8) return 'Minimum 8 characters';
    return null;
  }

  Future<void> _submit() async {
    setState(() {
      _submittedOnce = true;
      _nameError = _login ? null : _validateName(_name.text);
      _mobileError = _validateMobile(_mobile.text);
      _passError = _validatePass(_pass.text);
    });

    final hasError =
        _nameError != null || _mobileError != null || _passError != null;
    if (hasError) return;

    final auth = context.read<AuthProvider>();
    final phone = _mobile.text.trim();
    final pass = _pass.text;

    final ok = _login
        ? await auth.login(phone, pass)
        : await auth.register(
            name: _name.text.trim(),
            phone: phone,
            password: pass,
          );

    if (!mounted) return;
    if (ok) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => Shell(key: shellKey)),
        (r) => false,
      );
    } else {
      toast(context, auth.error ?? 'Authentication failed');
    }
  }

  Future<void> _forgotPasswordDialog() async {
    final phoneCtrl = TextEditingController(text: _mobile.text.trim());
    final otpCtrl = TextEditingController();
    final newPassCtrl = TextEditingController();
    bool otpSent = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Reset Password'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                decoration: const InputDecoration(
                  labelText: 'Mobile Number',
                  counterText: '',
                ),
              ),
              if (otpSent) ...[
                const SizedBox(height: 10),
                TextField(
                  controller: otpCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration: const InputDecoration(
                    labelText: '6-digit OTP',
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: newPassCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'New Password (min 8 chars)',
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _kGreenLight,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                final auth = context.read<AuthProvider>();
                if (!otpSent) {
                  final devOtp = await auth.forgotPassword(
                    phoneCtrl.text.trim(),
                  );
                  if (!ctx.mounted) return;
                  setS(() => otpSent = true);
                  toast(
                    context,
                    devOtp != null
                        ? 'OTP sent (Dev: $devOtp)'
                        : 'OTP sent to your mobile',
                  );
                } else {
                  final ok = await auth.resetPassword(
                    phone: phoneCtrl.text.trim(),
                    code: otpCtrl.text.trim(),
                    newPassword: newPassCtrl.text,
                  );
                  if (!ctx.mounted) return;
                  if (ok) {
                    Navigator.pop(ctx);
                    toast(context, 'Password updated! Please login.');
                  } else {
                    toast(context, auth.error ?? 'Failed to reset password');
                  }
                }
              },
              child: Text(otpSent ? 'Reset Password' : 'Send OTP'),
            ),
          ],
        ),
      ),
    );
  }

  void _switchMode(bool login) {
    if (_login == login) return;
    setState(() {
      _login = login;
      _nameError = null;
      _mobileError = null;
      _passError = null;
      _submittedOnce = false;
    });
  }

  @override
  void dispose() {
    _nameFocus.dispose();
    _mobileFocus.dispose();
    _passFocus.dispose();
    _name.dispose();
    _mobile.dispose();
    _pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final minBodyHeight =
        media.size.height - media.padding.top - media.padding.bottom;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minBodyHeight),
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 270,
                  child: IgnorePointer(
                    child: CustomPaint(painter: _TopArchBackgroundPainter()),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  height: 112,
                  child: IgnorePointer(
                    child: CustomPaint(painter: _BottomSkylinePainter()),
                  ),
                ),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 108),
                      child: Form(
                        key: _form,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(height: 16),
                            const SizedBox(
                              width: 112,
                              height: 76,
                              child: CustomPaint(painter: _DomeLogoPainter()),
                            ),
                            const SizedBox(height: 2),
                            RichText(
                              text: const TextSpan(
                                style: TextStyle(
                                  fontSize: 31,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.6,
                                  height: 1.1,
                                ),
                                children: [
                                  TextSpan(
                                    text: 'Masjid',
                                    style: TextStyle(color: Color(0xFF141B17)),
                                  ),
                                  TextSpan(
                                    text: 'Connect',
                                    style: TextStyle(color: Color(0xFF0A4D27)),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Masjids • Community • Ummah',
                              style: TextStyle(
                                color: Color(0xFF4F5D55),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.2,
                              ),
                            ),
                            const SizedBox(height: 26),
                            Text(
                              _login ? 'Welcome Back' : 'Create Account',
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                color: _kTitle,
                                letterSpacing: -0.4,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _login
                                  ? 'Login to stay connected with your Masjid\nand Muslim community.'
                                  : 'Sign up to stay connected with your Masjid\nand Muslim community.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: _kSubtitle,
                                fontSize: 13.5,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Container(
                              height: 48,
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F4F2),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: const Color(0xFFE5ECE8),
                                ),
                              ),
                              child: Row(
                                children: [
                                  _seg(
                                    'Login',
                                    _login,
                                    () => _switchMode(true),
                                  ),
                                  _seg(
                                    'Sign Up',
                                    !_login,
                                    () => _switchMode(false),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            if (!_login) ...[
                              _FieldShell(
                                focused: _nameFocus.hasFocus,
                                errorText: _nameError,
                                child: Row(
                                  children: [
                                    const Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 14,
                                      ),
                                      child: Icon(
                                        Icons.person_outline_rounded,
                                        color: _kGreenLight,
                                        size: 21,
                                      ),
                                    ),
                                    Container(
                                      width: 1,
                                      height: 26,
                                      color: _kBorder,
                                    ),
                                    Expanded(
                                      child: TextFormField(
                                        controller: _name,
                                        keyboardType: TextInputType.name,
                                        textCapitalization:
                                            TextCapitalization.words,
                                        focusNode: _nameFocus,
                                        textInputAction: TextInputAction.next,
                                        style: const TextStyle(
                                          fontSize: 14.5,
                                          color: _kTitle,
                                          fontWeight: FontWeight.w500,
                                        ),
                                        onChanged: (v) {
                                          if (_submittedOnce ||
                                              _nameError != null) {
                                            setState(
                                              () =>
                                                  _nameError = _validateName(v),
                                            );
                                          }
                                        },
                                        decoration: const InputDecoration(
                                          hintText: 'Full name',
                                          hintStyle: TextStyle(
                                            color: _kHint,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w400,
                                          ),
                                          border: InputBorder.none,
                                          isDense: true,
                                          contentPadding: EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 15,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            _FieldShell(
                              focused: _mobileFocus.hasFocus,
                              errorText: _mobileError,
                              child: Row(
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.only(
                                      left: 14,
                                      right: 10,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          '🇮🇳',
                                          style: TextStyle(fontSize: 18),
                                        ),
                                        SizedBox(width: 6),
                                        Text(
                                          '+91',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14,
                                            color: _kTitle,
                                          ),
                                        ),
                                        SizedBox(width: 2),
                                        Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          size: 18,
                                          color: _kSubtitle,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    width: 1,
                                    height: 26,
                                    color: _kBorder,
                                  ),
                                  Expanded(
                                    child: TextFormField(
                                      controller: _mobile,
                                      focusNode: _mobileFocus,
                                      keyboardType: TextInputType.phone,
                                      textInputAction: TextInputAction.next,
                                      maxLength: 10,
                                      style: const TextStyle(
                                        fontSize: 14.5,
                                        color: _kTitle,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      onChanged: (v) {
                                        if (_submittedOnce ||
                                            _mobileError != null) {
                                          setState(
                                            () => _mobileError =
                                                _validateMobile(v),
                                          );
                                        }
                                      },
                                      decoration: const InputDecoration(
                                        hintText: 'Enter mobile number',
                                        hintStyle: TextStyle(
                                          color: _kHint,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w400,
                                        ),
                                        counterText: '',
                                        border: InputBorder.none,
                                        isDense: true,
                                        contentPadding: EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 15,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            _FieldShell(
                              focused: _passFocus.hasFocus,
                              errorText: _passError,
                              child: Row(
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 14,
                                    ),
                                    child: Icon(
                                      Icons.lock_outline_rounded,
                                      color: _kGreenLight,
                                      size: 21,
                                    ),
                                  ),
                                  Container(
                                    width: 1,
                                    height: 26,
                                    color: _kBorder,
                                  ),
                                  Expanded(
                                    child: TextFormField(
                                      controller: _pass,
                                      focusNode: _passFocus,
                                      obscureText: _hide,
                                      textInputAction: TextInputAction.done,
                                      onFieldSubmitted: (_) => _submit(),
                                      style: const TextStyle(
                                        fontSize: 14.5,
                                        color: _kTitle,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      onChanged: (v) {
                                        if (_submittedOnce ||
                                            _passError != null) {
                                          setState(
                                            () => _passError = _validatePass(v),
                                          );
                                        }
                                      },
                                      decoration: InputDecoration(
                                        hintText: 'Enter password',
                                        hintStyle: const TextStyle(
                                          color: _kHint,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w400,
                                        ),
                                        border: InputBorder.none,
                                        isDense: true,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 15,
                                            ),
                                        suffixIcon: IconButton(
                                          splashRadius: 18,
                                          icon: Icon(
                                            _hide
                                                ? Icons.visibility_off_outlined
                                                : Icons.visibility_outlined,
                                            color: const Color(0xFF7D8781),
                                            size: 20,
                                          ),
                                          onPressed: () =>
                                              setState(() => _hide = !_hide),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (!_login) const SizedBox(height: 14),
                            if (_login)
                              Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.only(
                                    top: 8,
                                    bottom: 14,
                                    left: 8,
                                    right: 2,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                onPressed: _forgotPasswordDialog,
                                child: const Text(
                                  'Forgot Password?',
                                  style: TextStyle(
                                    color: _kGreenLight,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              height: 52,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [_kGreenLight, _kGreenDark],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [
                                  BoxShadow(
                                    color: _kGreenDark.withValues(alpha: 0.24),
                                    blurRadius: 12,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: Consumer<AuthProvider>(
                                builder: (_, auth, __) => ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  onPressed: auth.loading ? null : _submit,
                                  child: auth.loading
                                      ? const SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2.4,
                                          ),
                                        )
                                      : Text(
                                          _login ? 'Login' : 'Sign Up',
                                          style: const TextStyle(
                                            fontSize: 16.5,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.2,
                                          ),
                                        ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 22),
                            Row(
                              children: [
                                Expanded(
                                  child: Divider(
                                    color: Colors.grey.shade300,
                                    thickness: 0.9,
                                  ),
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 12),
                                  child: Text(
                                    'or continue with',
                                    style: TextStyle(
                                      color: Color(0xFF6A756E),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Divider(
                                    color: Colors.grey.shade300,
                                    thickness: 0.9,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _social(
                              const _GoogleGIcon(),
                              'Continue with Google',
                            ),
                            const SizedBox(height: 10),
                            _social(
                              const Icon(
                                Icons.apple,
                                color: Colors.black,
                                size: 22,
                              ),
                              'Continue with Apple',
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
        ),
      ),
    );
  }

  Widget _seg(String t, bool sel, VoidCallback onTap) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: sel
              ? const LinearGradient(
                  colors: [_kGreenLight, _kGreenDark],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                )
              : null,
          borderRadius: BorderRadius.circular(21),
          boxShadow: sel
              ? [
                  BoxShadow(
                    color: _kGreenDark.withValues(alpha: 0.2),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          t,
          style: TextStyle(
            color: sel ? Colors.white : const Color(0xFF344039),
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ),
    ),
  );

  Widget _social(Widget icon, String t) => SizedBox(
    height: 48,
    width: double.infinity,
    child: OutlinedButton(
      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.white,
        side: const BorderSide(color: _kBorder, width: 1.15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      onPressed: () => toast(
        context,
        'Please login with your mobile number & password',
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(width: 24, height: 24, child: Center(child: icon)),
          const SizedBox(width: 10),
          Text(
            t,
            style: const TextStyle(
              color: _kTitle,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    ),
  );
}

class _FieldShell extends StatelessWidget {
  final bool focused;
  final String? errorText;
  final Widget child;

  const _FieldShell({
    required this.focused,
    required this.errorText,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null;
    final borderColor = hasError
        ? _kBorderError
        : (focused ? _kBorderFocus : _kBorder);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          decoration: BoxDecoration(
            color: hasError ? const Color(0xFFFFFBFB) : Colors.white,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: borderColor,
              width: focused || hasError ? 1.4 : 1.1,
            ),
            boxShadow: focused
                ? [
                    BoxShadow(
                      color: (hasError ? _kBorderError : _kGreenLight)
                          .withValues(alpha: 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: child,
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: 5, left: 6),
            child: Row(
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  size: 13.5,
                  color: _kErrorText,
                ),
                const SizedBox(width: 4),
                Text(
                  errorText!,
                  style: const TextStyle(
                    color: _kErrorText,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _GoogleGIcon extends StatelessWidget {
  const _GoogleGIcon();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: const Size(18, 18), painter: _GoogleGPainter());
  }
}

class _GoogleGPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final stroke = s * 0.22;
    final rect = Rect.fromLTWH(stroke / 2, stroke / 2, s - stroke, s - stroke);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    p.color = const Color(0xFFEA4335);
    canvas.drawArc(rect, -math.pi * 0.85, math.pi * 0.65, false, p);

    p.color = const Color(0xFFFBBC05);
    canvas.drawArc(rect, math.pi * 0.72, math.pi * 0.43, false, p);

    p.color = const Color(0xFF34A853);
    canvas.drawArc(rect, math.pi * 0.14, math.pi * 0.58, false, p);

    p.color = const Color(0xFF4285F4);
    canvas.drawArc(rect, -math.pi * 0.02, math.pi * 0.22, false, p);

    canvas.drawLine(
      Offset(s * 0.52, s * 0.5),
      Offset(s * 0.96, s * 0.5),
      Paint()
        ..color = const Color(0xFF4285F4)
        ..strokeWidth = stroke * 0.92,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DomeLogoPainter extends CustomPainter {
  const _DomeLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    final grad = const LinearGradient(
      colors: [Color(0xFF148A4C), Color(0xFF063D1F)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ).createShader(Rect.fromLTWH(0, 0, w, h));

    final dome = Path()
      ..moveTo(cx - w * 0.36, h * 0.94)
      ..cubicTo(cx - w * 0.34, h * 0.62, cx - w * 0.07, h * 0.52, cx, h * 0.30)
      ..cubicTo(
        cx + w * 0.07,
        h * 0.52,
        cx + w * 0.34,
        h * 0.62,
        cx + w * 0.36,
        h * 0.94,
      )
      ..lineTo(cx + w * 0.27, h * 0.94)
      ..cubicTo(cx + w * 0.25, h * 0.65, cx + w * 0.05, h * 0.56, cx, h * 0.36)
      ..cubicTo(
        cx - w * 0.05,
        h * 0.56,
        cx - w * 0.25,
        h * 0.65,
        cx - w * 0.27,
        h * 0.94,
      )
      ..close();

    canvas.drawPath(dome, Paint()..shader = grad);

    canvas.drawLine(
      Offset(cx, h * 0.16),
      Offset(cx, h * 0.32),
      Paint()
        ..shader = grad
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );

    final crescentOuter = Path()
      ..addOval(
        Rect.fromCircle(center: Offset(cx, h * 0.115), radius: h * 0.085),
      );
    final crescentCut = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(cx + h * 0.032, h * 0.105),
          radius: h * 0.072,
        ),
      );
    final crescent = Path.combine(
      PathOperation.difference,
      crescentOuter,
      crescentCut,
    );
    canvas.drawPath(crescent, Paint()..shader = grad);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TopArchBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final arch = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.72)
      ..quadraticBezierTo(w * 0.92, h * 0.64, w * 0.90, h * 0.52)
      ..quadraticBezierTo(w * 0.90, h * 0.42, w * 0.80, h * 0.36)
      ..quadraticBezierTo(w * 0.82, h * 0.23, w * 0.68, h * 0.18)
      ..quadraticBezierTo(w * 0.56, h * 0.14, w * 0.50, h * 0.01)
      ..quadraticBezierTo(w * 0.44, h * 0.14, w * 0.32, h * 0.18)
      ..quadraticBezierTo(w * 0.18, h * 0.23, w * 0.20, h * 0.36)
      ..quadraticBezierTo(w * 0.10, h * 0.42, w * 0.10, h * 0.52)
      ..quadraticBezierTo(w * 0.08, h * 0.64, 0, h * 0.72)
      ..close();

    canvas.saveLayer(Rect.fromLTWH(0, 0, w, h), Paint());
    canvas.clipPath(arch);

    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFFEAF3EE),
    );

    final latticePaint = Paint()
      ..color = const Color(0xFF0E6B3A).withValues(alpha: 0.11)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..isAntiAlias = true;

    const step = 34.0;
    for (double y = -step; y < h + step; y += step) {
      for (double x = -step; x < w + step; x += step) {
        final cx = x + (((y ~/ step) % 2 == 0) ? 0 : step / 2);
        final diamond = Path()
          ..moveTo(cx, y - step / 2)
          ..lineTo(cx + step / 2, y)
          ..lineTo(cx, y + step / 2)
          ..lineTo(cx - step / 2, y)
          ..close();
        canvas.drawPath(diamond, latticePaint);
        canvas.drawCircle(Offset(cx, y), step * 0.22, latticePaint);
      }
    }

    canvas.restore();

    final border = Path()
      ..moveTo(0, h * 0.72)
      ..quadraticBezierTo(w * 0.08, h * 0.64, w * 0.10, h * 0.52)
      ..quadraticBezierTo(w * 0.10, h * 0.42, w * 0.20, h * 0.36)
      ..quadraticBezierTo(w * 0.18, h * 0.23, w * 0.32, h * 0.18)
      ..quadraticBezierTo(w * 0.44, h * 0.14, w * 0.50, h * 0.01)
      ..quadraticBezierTo(w * 0.56, h * 0.14, w * 0.68, h * 0.18)
      ..quadraticBezierTo(w * 0.82, h * 0.23, w * 0.80, h * 0.36)
      ..quadraticBezierTo(w * 0.90, h * 0.42, w * 0.90, h * 0.52)
      ..quadraticBezierTo(w * 0.92, h * 0.64, w, h * 0.72);

    canvas.drawPath(
      border,
      Paint()
        ..color = const Color(0xFFCDE2D6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..isAntiAlias = true,
    );

    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.62, w, h * 0.38),
      Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0.0),
            Colors.white.withValues(alpha: 0.92),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, h * 0.62, w, h * 0.38)),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BottomSkylinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final p = Paint()
      ..isAntiAlias = true
      ..shader = LinearGradient(
        colors: [
          const Color(0xFF0E6B3A).withValues(alpha: 0.08),
          const Color(0xFF0E6B3A).withValues(alpha: 0.22),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final path = Path()..moveTo(0, h);
    path.lineTo(0, h * 0.78);
    path.lineTo(w * 0.08, h * 0.78);
    path.lineTo(w * 0.08, h * 0.55);
    path.quadraticBezierTo(w * 0.11, h * 0.42, w * 0.14, h * 0.55);
    path.lineTo(w * 0.14, h * 0.78);
    path.lineTo(w * 0.18, h * 0.78);

    path.lineTo(w * 0.18, h * 0.38);
    path.lineTo(w * 0.205, h * 0.38);
    path.lineTo(w * 0.205, h * 0.72);

    path.lineTo(w * 0.25, h * 0.72);
    path.quadraticBezierTo(w * 0.29, h * 0.48, w * 0.33, h * 0.72);
    path.lineTo(w * 0.36, h * 0.72);

    path.lineTo(w * 0.36, h * 0.60);
    path.cubicTo(w * 0.37, h * 0.32, w * 0.45, h * 0.28, w * 0.47, h * 0.16);
    path.cubicTo(w * 0.49, h * 0.28, w * 0.57, h * 0.32, w * 0.58, h * 0.60);
    path.lineTo(w * 0.58, h * 0.74);

    path.lineTo(w * 0.62, h * 0.74);
    path.lineTo(w * 0.62, h * 0.24);
    path.lineTo(w * 0.65, h * 0.24);
    path.lineTo(w * 0.65, h * 0.74);

    path.lineTo(w * 0.69, h * 0.74);
    path.quadraticBezierTo(w * 0.74, h * 0.50, w * 0.79, h * 0.74);
    path.lineTo(w * 0.83, h * 0.74);

    path.lineTo(w * 0.83, h * 0.42);
    path.lineTo(w * 0.86, h * 0.42);
    path.lineTo(w * 0.86, h * 0.76);

    path.lineTo(w * 0.91, h * 0.76);
    path.quadraticBezierTo(w * 0.95, h * 0.58, w, h * 0.74);
    path.lineTo(w, h);
    path.close();

    canvas.drawPath(path, p);

    canvas.drawRect(Rect.fromLTWH(w * 0.466, h * 0.10, 2.2, h * 0.08), p);
    canvas.drawCircle(Offset(w * 0.192, h * 0.36), 4, p);
    canvas.drawCircle(Offset(w * 0.635, h * 0.21), 5, p);
    canvas.drawCircle(Offset(w * 0.845, h * 0.39), 4, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
