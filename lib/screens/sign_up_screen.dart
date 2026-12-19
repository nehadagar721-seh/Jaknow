import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/boojho_voice.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/test_mode_note.dart';
import '../widgets/back_circle_button.dart';
import '../widgets/boojho_says.dart';
import '../widgets/coming_soon.dart';
import '../services/backend.dart';
import 'home_screen.dart';
import 'class_screen.dart';
import 'log_in_screen.dart';
import '../l10n/language.dart';

/// Third screen: create an account with name, mobile number and a
/// 6-digit password.
///
/// There's no server yet, so "Sign up" only checks the form.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat();

  final BoojhoVoice _voice = BoojhoVoice.instance;

  // The form checks every box when "Sign up" is pressed.
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _agreed = false;
  bool _showPassword = false; // the eye button switches this
  bool _busy = false; // true while waiting for the server
  String? _serverError; // e.g. "This mobile number already has an account"
  bool _showAgreeError = false;

  static String get _message => tr('Namaste! Let’s start your first streak.');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _voice.say(_message));
    Backend.instance.profileChanges.addListener(_backFromGoogle);
  }

  /// "Continue with Google": opens Google's sign-in page.
  Future<void> _google() async {
    setState(() => _serverError = null);
    try {
      await Backend.instance.startGoogleSignIn();
    } on BackendException catch (e) {
      setState(() => _serverError = e.message);
    }
  }

  /// On phones: the user is back from Google and logged in.
  void _backFromGoogle() {
    final profile = Backend.instance.profileChanges.value;
    if (profile != null && mounted) openAfterLogin(context, profile);
  }

  @override
  void dispose() {
    Backend.instance.profileChanges.removeListener(_backFromGoogle);
    _voice.stop();
    _clock.dispose();
    _nameController.dispose();
    _mobileController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ---------- Checks for each box (null means "looks fine") ----------

  String? _checkName(String? value) {
    if ((value ?? '').trim().length < 2) return tr('Please enter your name');
    return null;
  }

  String? _checkMobile(String? value) {
    // Indian mobile numbers have 10 digits and start with 6, 7, 8 or 9.
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(value ?? '')) {
      return tr('Enter a valid 10-digit mobile number');
    }
    return null;
  }

  String? _checkPassword(String? value) {
    if ((value ?? '').length != 6) {
      return tr('Password must be exactly 6 digits');
    }
    return null;
  }

  Future<void> _signUp() async {
    if (_busy) return;
    FocusScope.of(context).unfocus(); // hide the keyboard
    final formOk = _formKey.currentState!.validate();
    setState(() {
      _showAgreeError = !_agreed;
      _serverError = null;
    });
    if (!formOk || !_agreed) return;

    // Create the account on the backend (Supabase, or test mode).
    setState(() => _busy = true);
    try {
      final profile = await Backend.instance.signUp(
        name: _nameController.text.trim(),
        mobile: _mobileController.text,
        password: _passwordController.text,
      );
      if (!mounted) return;
      BoojhoVoice.instance.stop();
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ClassScreen(name: profile.firstName)),
      );
    } on BackendException catch (e) {
      setState(() => _serverError = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        // Tapping anywhere outside a box hides the keyboard.
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          behavior: HitTestBehavior.translucent,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      BackCircleButton(
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const Spacer(),
                      // Go straight to Home without signing up.
                      TextButton(
                        onPressed: () => openHome(context),
                        child: Text(
                          tr('Skip'),
                          style: AppTextStyles.link.copyWith(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  ValueListenableBuilder<bool>(
                    valueListenable: _voice.isSpeaking,
                    builder: (context, speaking, _) => BoojhoSays(
                      message: _message,
                      animation: _clock,
                      isSpeaking: speaking,
                      onTap: () => _voice.sayNow(_message),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(tr('Create your account'), style: AppTextStyles.display),
                  const TestModeNote(),
                  const SizedBox(height: 8),
                  Text(
                    tr(
                      'Quizzes, current affairs and lessons, all in one daily habit.',
                    ),
                    style: AppTextStyles.subtitle,
                  ),
                  const SizedBox(height: 22),

                  // Full name
                  Text(tr('Full name'), style: AppTextStyles.fieldLabel),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _nameController,
                    style: AppTextStyles.fieldText,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.name],
                    decoration: InputDecoration(hintText: tr('Your name')),
                    validator: _checkName,
                  ),
                  const SizedBox(height: 18),

                  // Mobile number: fixed "+91" box, then the number
                  Text(tr('Mobile number'), style: AppTextStyles.fieldLabel),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _CountryCode(),
                      const SizedBox(width: 9),
                      Expanded(
                        child: TextFormField(
                          controller: _mobileController,
                          style: AppTextStyles.fieldText,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [
                            AutofillHints.telephoneNumberNational,
                          ],
                          // Only digits, and at most 10 of them.
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(10),
                          ],
                          decoration: InputDecoration(
                            hintText: tr('10-digit number'),
                          ),
                          validator: _checkMobile,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Password: exactly 6 digits, hidden as dots
                  Text(tr('Password'), style: AppTextStyles.fieldLabel),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _passwordController,
                    style: AppTextStyles.fieldText,
                    obscureText: !_showPassword,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.newPassword],
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    decoration: InputDecoration(
                      hintText: tr('6-digit password'),
                      // Eye button: show or hide the digits.
                      suffixIcon: IconButton(
                        tooltip: _showPassword
                            ? tr('Hide password')
                            : tr('Show password'),
                        color: AppColors.muted,
                        icon: Icon(
                          _showPassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                        onPressed: () =>
                            setState(() => _showPassword = !_showPassword),
                      ),
                    ),
                    validator: _checkPassword,
                    onFieldSubmitted: (_) => _signUp(),
                  ),
                  const SizedBox(height: 16),

                  _AgreeRow(
                    agreed: _agreed,
                    onChanged: (value) => setState(() {
                      _agreed = value;
                      if (value) _showAgreeError = false;
                    }),
                  ),
                  if (_showAgreeError)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        tr('Please agree to the Terms and Privacy Policy'),
                        style: AppTextStyles.bodyMuted.copyWith(
                          color: AppColors.error,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  const SizedBox(height: 20),

                  if (_serverError != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        _serverError!,
                        style: AppTextStyles.bodyMuted.copyWith(
                          color: AppColors.error,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  _PillButton(
                    label: tr('Sign up'),
                    dark: true,
                    busy: _busy,
                    onPressed: _signUp,
                  ),
                  const SizedBox(height: 14),
                  const _OrDivider(),
                  const SizedBox(height: 14),
                  _PillButton(
                    label: tr('Continue with Google'),
                    dark: false,
                    onPressed: _google,
                  ),
                  const SizedBox(height: 46),

                  // "Already have an account? Log in"
                  // Wrap (not Row) so it can go onto two lines on small
                  // screens or with large text, instead of being cut off.
                  Center(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          tr('Already have an account?'),
                          style: AppTextStyles.subtitle,
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const LogInScreen(),
                            ),
                          ),
                          child: Text(
                            tr('Log in'),
                            style: AppTextStyles.link.copyWith(fontSize: 16),
                          ),
                        ),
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
}

// ---------- Small pieces of this screen ----------

/// The fixed "+91" box in front of the mobile number.
class _CountryCode extends StatelessWidget {
  const _CountryCode();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 54,
      height: 51,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.line, width: 1.2),
      ),
      child: Text(
        '+91',
        style: AppTextStyles.fieldText.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// Checkbox with "I agree to the Terms and Privacy Policy".
class _AgreeRow extends StatelessWidget {
  const _AgreeRow({required this.agreed, required this.onChanged});

  final bool agreed;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final linkStyle = AppTextStyles.link.copyWith(fontSize: 14);
    return Row(
      children: [
        SizedBox.square(
          dimension: 22,
          child: Checkbox(
            value: agreed,
            onChanged: (value) => onChanged(value ?? false),
            activeColor: AppColors.indigo,
            side: const BorderSide(color: AppColors.muted, width: 1.2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              GestureDetector(
                onTap: () => onChanged(!agreed),
                child: Text(
                  tr('I agree to the '),
                  style: AppTextStyles.subtitle.copyWith(fontSize: 14),
                ),
              ),
              GestureDetector(
                onTap: () => showComingSoon(context, tr('The Terms page')),
                child: Text(tr('Terms'), style: linkStyle),
              ),
              Text(
                tr(' and '),
                style: AppTextStyles.subtitle.copyWith(fontSize: 14),
              ),
              GestureDetector(
                onTap: () =>
                    showComingSoon(context, tr('The Privacy Policy page')),
                child: Text(tr('Privacy Policy'), style: linkStyle),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Thin line – "or" – thin line.
class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.line, thickness: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            tr('or'),
            style: AppTextStyles.subtitle.copyWith(fontSize: 14),
          ),
        ),
        const Expanded(child: Divider(color: AppColors.line, thickness: 1)),
      ],
    );
  }
}

/// Full-width pill button: dark ("Sign up") or white with a border
/// ("Continue with Google").
class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.label,
    required this.dark,
    required this.onPressed,
    this.busy = false,
  });

  final String label;
  final bool dark;
  final VoidCallback onPressed;

  /// true = show a small spinner instead of the label.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: dark ? 56 : 52,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: dark ? AppColors.ink : AppColors.white,
          foregroundColor: dark ? AppColors.white : AppColors.ink,
          elevation: 0,
          shape: StadiumBorder(
            side: dark
                ? BorderSide.none
                : const BorderSide(color: AppColors.line, width: 1.2),
          ),
          textStyle: AppTextStyles.button.copyWith(fontSize: 17),
        ),
        onPressed: onPressed,
        child: busy
            ? const SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.white,
                ),
              )
            : Text(label),
      ),
    );
  }
}
