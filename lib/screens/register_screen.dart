import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _canteenController = TextEditingController();

  bool _loading = false;
  String _selectedRole = 'customer';

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _canteenController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      final supabase = Supabase.instance.client;

      final res = await supabase.auth.signUp(
        email: _email.text.trim(),
        password: _password.text.trim(),
        data: {
          'role': _selectedRole,
          'canteen':
              _selectedRole == 'vendor' ? _canteenController.text.trim() : null,
        },
      );

      if (!mounted) return;

      final user = res.user ?? supabase.auth.currentUser;
      if (user != null) {
        try {
          await supabase.from('profiles').insert({
            'id': user.id,
            'email': _email.text.trim(),
            'role': _selectedRole,
            'canteen': _selectedRole == 'vendor'
                ? _canteenController.text.trim()
                : null,
          });
        } catch (profileError) {
          debugPrint('Profile insert error: $profileError');
          // Continue even if profile insert fails - user is still registered
        }

        // Auto-login the user after successful registration
        try {
          await supabase.auth.signInWithPassword(
            email: _email.text.trim(),
            password: _password.text.trim(),
          );

          if (!mounted) return;

          // Navigate to appropriate screen based on role
          final profile = await supabase
              .from('profiles')
              .select('role')
              .eq('id', user.id)
              .single();

          if (!mounted) return;

          final role = profile['role'];
          if (role == 'vendor') {
            Navigator.pushReplacementNamed(context, '/vendor');
          } else if (role == 'customer') {
            Navigator.pushReplacementNamed(context, '/customer');
          } else if (role == 'delivery') {
            Navigator.pushReplacementNamed(context, '/delivery');
          }
          return;
        } catch (loginError) {
          debugPrint('Auto-login failed: $loginError');
          // Fall back to manual login
        }
      }

      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Registration successful. Please login to continue.'),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      messenger.showSnackBar(
        SnackBar(content: Text('Registration failed: ${e.toString()}')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[50],
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Card(
            elevation: 8,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            shadowColor: const Color.fromARGB(128, 255, 87, 34),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Create Account',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _email,
                    decoration: InputDecoration(
                      labelText: 'Email',
                      prefixIcon: const Icon(Icons.email, color: Colors.green),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) =>
                        value == null || value.trim().isEmpty ? 'Enter email' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _password,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon:
                          const Icon(Icons.lock_outline, color: Colors.green),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    obscureText: true,
                    validator: (value) => value != null && value.trim().length < 6
                        ? 'Min 6 characters'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedRole,
                    decoration: InputDecoration(
                      labelText: 'Register As',
                      prefixIcon:
                          const Icon(Icons.person_outline, color: Colors.green),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'customer', child: Text('Customer')),
                      DropdownMenuItem(value: 'vendor', child: Text('Vendor')),
                      DropdownMenuItem(value: 'delivery', child: Text('Delivery Agent')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedRole = value!;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  if (_selectedRole == 'vendor')
                    TextFormField(
                      controller: _canteenController,
                      decoration: InputDecoration(
                        labelText: 'Canteen Name',
                        prefixIcon:
                            const Icon(Icons.storefront, color: Colors.green),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (value) {
                        if (_selectedRole == 'vendor' &&
                            (value == null || value.trim().isEmpty)) {
                          return 'Enter canteen name';
                        }
                        return null;
                      },
                    ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _loading ? null : _register,
                      child: _loading
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                          : const Text(
                              'Register',
                              style: TextStyle(fontSize: 16),
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      'Already have an account? Login',
                      style: TextStyle(color: Colors.green),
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