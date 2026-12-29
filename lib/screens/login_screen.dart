import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../services/session_service.dart';
import '../theme/app_theme.dart';
import '../theme/planty_icon.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_fields.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.session});
  final SessionService session;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_busy || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    String? error;
    try {
      if (!await widget.session.login(_username.text.trim(), _password.text)) {
        error = 'Incorrect username or password.';
      }
    } catch (_) {
      error = 'Could not save your session. Please try again.';
    }
    if (mounted && error != null) {
      setState(() {
        _error = error;
        _busy = false;
      });
    }
  }

  Widget _field(
    String label,
    String hint,
    TextEditingController controller, {
    bool password = false,
  }) {
    final outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(70),
      borderSide: const BorderSide(color: PlantyColors.cardOutline),
    );
    return AppTextField(
      label: label,
      controller: controller,
      obscureText: password,
      enabled: !_busy,
      validator: (value) => value == null || value.trim().isEmpty
          ? 'Enter your ${label.toLowerCase()}.'
          : null,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        labelStyle: GardenCardTheme.text.copyWith(fontSize: 16),
        hintStyle: GardenCardTheme.text.copyWith(
          color: const Color(0xff9f9b9b),
          fontSize: 16,
        ),
        enabledBorder: outline,
        border: outline,
        contentPadding: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    body: LayoutBuilder(
      builder: (context, bounds) {
        final size = MediaQuery.sizeOf(context);
        final scale = math.max(size.width / 412, size.height / 917);
        final spacing = math.min(bounds.maxHeight / 917, 1.0);
        return Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              left: (size.width - 412 * scale) / 2 - 33 * scale,
              top: (size.height - 917 * scale) / 2 - 347 * scale,
              width: 736 * scale,
              height: 1308 * scale,
              child: Image.asset(
                'assets/login_leaves.png',
                fit: BoxFit.cover,
                opacity: const AlwaysStoppedAnimation(.25 * .63),
                excludeFromSemantics: true,
              ),
            ),
            SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  24,
                  math.max(
                    16,
                    186 * spacing - MediaQuery.paddingOf(context).top,
                  ),
                  24,
                  24,
                ),
                child: Center(
                  child: SizedBox(
                    width: math.min(390, size.width * 332 / 412),
                    child: Form(
                      key: _form,
                      child: Column(
                        children: [
                          SizedBox(
                            height: 68,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                PlantyIcon.psychiatry.build(
                                  size: 47,
                                  color: PlantyColors.figLeaf,
                                ),
                                const SizedBox(width: 15),
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      'Planty',
                                      style: GardenCardTheme.text.copyWith(
                                        fontSize: 41,
                                        fontWeight: FontWeight.w500,
                                        letterSpacing: 1,
                                        color: PlantyColors.figLeaf,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 24),
                              ],
                            ),
                          ),
                          SizedBox(height: 79 * spacing),
                          _field('Username', 'eg. Giorgos Siolas', _username),
                          const SizedBox(height: 21),
                          _field(
                            'Password',
                            'eg. 12345',
                            _password,
                            password: true,
                          ),
                          if (_error case final message?)
                            Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: Semantics(
                                liveRegion: true,
                                child: Text(
                                  message,
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                                ),
                              ),
                            ),
                          SizedBox(height: 84 * spacing),
                          FilledButtonTheme(
                            data: FilledButtonThemeData(
                              style: FilledButton.styleFrom(
                                backgroundColor: PlantyColors.figLeaf,
                                foregroundColor: Colors.white,
                                textStyle: GardenCardTheme.text.copyWith(
                                  fontSize: 20,
                                ),
                              ),
                            ),
                            child: SizedBox(
                              height: 68,
                              child: PrimaryButton(
                                text: 'Login',
                                onPressed: _login,
                                loading: _busy,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}
