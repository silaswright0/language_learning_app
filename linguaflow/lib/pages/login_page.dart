import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:linguaflow/providers/user_provider.dart';
import 'package:linguaflow/pages/home_page.dart';

class LoginPage extends StatefulWidget {
    const LoginPage({super.key});

    @override
    State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
    final TextEditingController _usernameController = TextEditingController();
    final TextEditingController _passwordController = TextEditingController();
    final TextEditingController _confirmPasswordController = TextEditingController();
    final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
    bool _obscurePassword = true;
    bool _obscureConfirmPassword = true;
    bool _createAccountMode = false;

    @override
    void dispose() {
        _usernameController.dispose();
        _passwordController.dispose();
        _confirmPasswordController.dispose();
        super.dispose();
    }

    void _submitAuth() {
        if (!_formKey.currentState!.validate()) {
            return;
        }

        final username = _usernameController.text.trim();
        final password = _passwordController.text;
        final userProvider = context.read<UserProvider>();

        final bool success;
        if (_createAccountMode) {
            success = userProvider.createAccount(
                newUsername: username,
                newPassword: password,
            );
        } else {
            success = userProvider.signIn(
                newUsername: username,
                newPassword: password,
            );
        }

        if (!success) {
            final message = _createAccountMode
                ? 'That username already exists. Try another one.'
                : 'Invalid username or password.';
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(message)),
            );
            return;
        }

        Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomePage()),
        );
    }

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            body: Container(
                decoration: const BoxDecoration(
                    gradient: LinearGradient(
                        colors: [Color(0xFFEEF5FF), Color(0xFFD9E8FF), Color(0xFFC8D2FF)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                    ),
                ),
                child: SafeArea(
                    child: Stack(
                        children: [
                            Positioned(
                                top: -90,
                                right: -40,
                                child: Container(
                                    width: 220,
                                    height: 220,
                                    decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.35),
                                        shape: BoxShape.circle,
                                    ),
                                ),
                            ),
                            Positioned(
                                bottom: -60,
                                left: -30,
                                child: Container(
                                    width: 180,
                                    height: 180,
                                    decoration: BoxDecoration(
                                        color: Colors.indigo.withValues(alpha: 0.15),
                                        shape: BoxShape.circle,
                                    ),
                                ),
                            ),
                            Center(
                                child: SingleChildScrollView(
                                    padding: const EdgeInsets.all(24),
                                    child: ConstrainedBox(
                                        constraints: const BoxConstraints(maxWidth: 420),
                                        child: DecoratedBox(
                                            decoration: BoxDecoration(
                                                color: Colors.white.withValues(alpha: 0.88),
                                                borderRadius: BorderRadius.circular(28),
                                                boxShadow: const [
                                                    BoxShadow(
                                                        color: Color(0x260D1B3A),
                                                        blurRadius: 24,
                                                        offset: Offset(0, 10),
                                                    ),
                                                ],
                                            ),
                                            child: Padding(
                                                padding: const EdgeInsets.all(24),
                                                child: Form(
                                                    key: _formKey,
                                                    child: Column(
                                                        crossAxisAlignment: CrossAxisAlignment.stretch,
                                                        children: [
                                                            const Icon(
                                                                Icons.auto_stories_rounded,
                                                                size: 48,
                                                                color: Colors.indigo,
                                                            ),
                                                            const SizedBox(height: 10),
                                                            const Text(
                                                                'LinguaFlow',
                                                                textAlign: TextAlign.center,
                                                                style: TextStyle(
                                                                    fontSize: 34,
                                                                    fontWeight: FontWeight.w800,
                                                                    letterSpacing: -0.4,
                                                                ),
                                                            ),
                                                            const SizedBox(height: 6),
                                                            Text(
                                                                _createAccountMode
                                                                    ? 'Create your account and start building decks.'
                                                                    : 'Sign in and continue your practice.',
                                                                textAlign: TextAlign.center,
                                                                style: const TextStyle(color: Colors.black54),
                                                            ),
                                                            const SizedBox(height: 22),
                                                            Container(
                                                                padding: const EdgeInsets.all(4),
                                                                decoration: BoxDecoration(
                                                                    color: const Color(0xFFE9EEFF),
                                                                    borderRadius: BorderRadius.circular(14),
                                                                ),
                                                                child: Row(
                                                                    children: [
                                                                        Expanded(
                                                                            child: _AuthTabButton(
                                                                                label: 'Sign In',
                                                                                selected: !_createAccountMode,
                                                                                onTap: () {
                                                                                    setState(() {
                                                                                        _createAccountMode = false;
                                                                                    });
                                                                                },
                                                                            ),
                                                                        ),
                                                                        Expanded(
                                                                            child: _AuthTabButton(
                                                                                label: 'Create Account',
                                                                                selected: _createAccountMode,
                                                                                onTap: () {
                                                                                    setState(() {
                                                                                        _createAccountMode = true;
                                                                                    });
                                                                                },
                                                                            ),
                                                                        ),
                                                                    ],
                                                                ),
                                                            ),
                                                            const SizedBox(height: 18),
                                                            TextFormField(
                                                                controller: _usernameController,
                                                                decoration: const InputDecoration(
                                                                    labelText: 'Username',
                                                                    prefixIcon: Icon(Icons.person_outline),
                                                                    border: OutlineInputBorder(),
                                                                    filled: true,
                                                                    fillColor: Colors.white,
                                                                ),
                                                                textInputAction: TextInputAction.next,
                                                                validator: (value) {
                                                                    if (value == null || value.trim().isEmpty) {
                                                                        return 'Please enter a username';
                                                                    }
                                                                    if (value.trim().length < 3) {
                                                                        return 'Use at least 3 characters';
                                                                    }
                                                                    return null;
                                                                },
                                                            ),
                                                            const SizedBox(height: 14),
                                                            TextFormField(
                                                                controller: _passwordController,
                                                                obscureText: _obscurePassword,
                                                                decoration: InputDecoration(
                                                                    labelText: 'Password',
                                                                    prefixIcon: const Icon(Icons.lock_outline),
                                                                    border: const OutlineInputBorder(),
                                                                    filled: true,
                                                                    fillColor: Colors.white,
                                                                    suffixIcon: IconButton(
                                                                        onPressed: () {
                                                                            setState(() {
                                                                                _obscurePassword = !_obscurePassword;
                                                                            });
                                                                        },
                                                                        icon: Icon(
                                                                            _obscurePassword
                                                                                ? Icons.visibility_outlined
                                                                                : Icons.visibility_off_outlined,
                                                                        ),
                                                                    ),
                                                                ),
                                                                textInputAction: _createAccountMode
                                                                    ? TextInputAction.next
                                                                    : TextInputAction.done,
                                                                onFieldSubmitted: (_) {
                                                                    if (!_createAccountMode) {
                                                                        _submitAuth();
                                                                    }
                                                                },
                                                                validator: (value) {
                                                                    if (value == null || value.isEmpty) {
                                                                        return 'Please enter a password';
                                                                    }
                                                                    if (value.length < 4) {
                                                                        return 'Use at least 4 characters';
                                                                    }
                                                                    return null;
                                                                },
                                                            ),
                                                            if (_createAccountMode) ...[
                                                                const SizedBox(height: 14),
                                                                TextFormField(
                                                                    controller: _confirmPasswordController,
                                                                    obscureText: _obscureConfirmPassword,
                                                                    decoration: InputDecoration(
                                                                        labelText: 'Confirm Password',
                                                                        prefixIcon: const Icon(Icons.verified_user_outlined),
                                                                        border: const OutlineInputBorder(),
                                                                        filled: true,
                                                                        fillColor: Colors.white,
                                                                        suffixIcon: IconButton(
                                                                            onPressed: () {
                                                                                setState(() {
                                                                                    _obscureConfirmPassword = !_obscureConfirmPassword;
                                                                                });
                                                                            },
                                                                            icon: Icon(
                                                                                _obscureConfirmPassword
                                                                                    ? Icons.visibility_outlined
                                                                                    : Icons.visibility_off_outlined,
                                                                            ),
                                                                        ),
                                                                    ),
                                                                    onFieldSubmitted: (_) => _submitAuth(),
                                                                    validator: (value) {
                                                                        if (!_createAccountMode) {
                                                                            return null;
                                                                        }
                                                                        if (value == null || value.isEmpty) {
                                                                            return 'Please confirm your password';
                                                                        }
                                                                        if (value != _passwordController.text) {
                                                                            return 'Passwords do not match';
                                                                        }
                                                                        return null;
                                                                    },
                                                                ),
                                                            ],
                                                            const SizedBox(height: 20),
                                                            SizedBox(
                                                                height: 52,
                                                                child: ElevatedButton(
                                                                    onPressed: _submitAuth,
                                                                    child: Text(_createAccountMode ? 'Create Account' : 'Log In'),
                                                                ),
                                                            ),
                                                      
                                                        ],
                                                    ),
                                                ),
                                            ),
                                        ),
                                    ),
                                ),
                            ),
                        ],
                    ),
                ),
            ),
        );
    }
}

class _AuthTabButton extends StatelessWidget {
    const _AuthTabButton({
        required this.label,
        required this.selected,
        required this.onTap,
    });

    final String label;
    final bool selected;
    final VoidCallback onTap;

    @override
    Widget build(BuildContext context) {
        return AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            child: Material(
                color: selected ? Colors.white : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: onTap,
                    child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                            label,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: selected ? Colors.indigo : Colors.black54,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                            ),
                        ),
                    ),
                ),
            ),
        );
    }
}