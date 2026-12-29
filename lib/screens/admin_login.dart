
import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import 'admin_dashboard.dart';

class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key});

  @override
  State<AdminLoginPage> createState() =>
      _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {
  static const green = Color(0xFF216B40);

  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  bool obscurePassword = true;
  bool isLoading = true;
  bool isSubmitting = false;
  bool isFirstSetup = false;
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    checkAdmin();
  }

  // Check existing admin account
  Future<void> checkAdmin() async {
    setState(() {
      isLoading = true;
      hasError = false;
    });

    try {
      final exists =
          await DatabaseHelper.instance.adminExists();

      if (!mounted) return;

      setState(() {
        isFirstSetup = !exists;
        isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        hasError = true;
      });
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // Display notification
  void showMessage(
    String message, {
    bool success = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            success ? green : Colors.red,
      ),
    );
  }

  // Admin registration and authentication
  Future<void> submit() async {
    if (isSubmitting) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      isSubmitting = true;
    });

    try {
      // First-time admin setup
      if (isFirstSetup) {
        final created =
            await DatabaseHelper.instance.createAdmin(
          name: nameController.text.trim(),
          username: usernameController.text.trim(),
          password: passwordController.text,
        );

        if (!mounted) return;

        if (created) {
          passwordController.clear();

          setState(() {
            isFirstSetup = false;
          });

          showMessage(
            'Admin account created successfully. Please login.',
            success: true,
          );
        } else {
          showMessage(
            'Admin setup unavailable. Please try logging in.',
          );

          await checkAdmin();
        }
      } else {
        // Authenticate existing admin
        final authenticated =
            await DatabaseHelper.instance.loginAdmin(
          username: usernameController.text.trim(),
          password: passwordController.text,
        );

        if (!mounted) return;

        if (authenticated) {
          passwordController.clear();

          // Open Admin Dashboard
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  const AdminDashboardPage(),
            ),
          );
        } else {
          passwordController.clear();

          showMessage(
            'Invalid username or password.',
          );
        }
      }
    } catch (_) {
      if (!mounted) return;

      showMessage(
        'Unable to complete request. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  // Input field design
  InputDecoration fieldDecoration({
    required String label,
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon),
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isFirstSetup
              ? 'Admin Setup'
              : 'Admin Login',
        ),
        backgroundColor: green,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : hasError
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Unable to load admin account.',
                        ),

                        const SizedBox(height: 12),

                        ElevatedButton(
                          onPressed: checkAdmin,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  )
                : buildLoginForm(),
      ),
    );
  }

  Widget buildLoginForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 24),

            // Admin Icon
            const CircleAvatar(
              radius: 50,
              backgroundColor: green,
              child: Icon(
                Icons.admin_panel_settings,
                size: 60,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 24),

            // Page Heading
            Text(
              isFirstSetup
                  ? 'Create Admin Account'
                  : 'Admin Portal',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
                color: green,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              isFirstSetup
                  ? 'Set up the first administrator account.'
                  : 'Sign in to manage TreeQuest records.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                color: Colors.black54,
              ),
            ),

            const SizedBox(height: 28),

            // Login Form
            Card(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.stretch,
                  children: [
                    // Full Name (First Setup Only)
                    if (isFirstSetup) ...[
                      TextFormField(
                        controller: nameController,
                        enabled: !isSubmitting,
                        decoration: fieldDecoration(
                          label: 'Full Name',
                          hint: 'Enter admin name',
                          icon: Icons.badge,
                        ),
                        validator: (value) {
                          if (value == null ||
                              value.trim().isEmpty) {
                            return 'Please enter full name';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 20),
                    ],

                    // Username
                    TextFormField(
                      controller: usernameController,
                      enabled: !isSubmitting,
                      textInputAction:
                          TextInputAction.next,
                      decoration: fieldDecoration(
                        label: 'Username',
                        hint: 'Enter username',
                        icon: Icons.person,
                      ),
                      validator: (value) {
                        if (value == null ||
                            value.trim().isEmpty) {
                          return 'Please enter username';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    // Password
                    TextFormField(
                      controller: passwordController,
                      enabled: !isSubmitting,
                      obscureText: obscurePassword,
                      enableSuggestions: false,
                      autocorrect: false,
                      decoration: fieldDecoration(
                        label: 'Password',
                        hint: 'Enter password',
                        icon: Icons.lock,
                        suffixIcon: IconButton(
                          tooltip: obscurePassword
                              ? 'Show password'
                              : 'Hide password',
                          icon: Icon(
                            obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(() {
                              obscurePassword =
                                  !obscurePassword;
                            });
                          },
                        ),
                      ),
                      validator: (value) {
                        if (value == null ||
                            value.isEmpty) {
                          return 'Please enter password';
                        }

                        if (isFirstSetup &&
                            value.length < 12) {
                          return 'Use at least 12 characters';
                        }

                        return null;
                      },
                      onFieldSubmitted: (_) => submit(),
                    ),

                    const SizedBox(height: 24),

                    // Login or Create Account Button
                    ElevatedButton.icon(
                      onPressed:
                          isSubmitting ? null : submit,
                      icon: isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child:
                                  CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : Icon(
                              isFirstSetup
                                  ? Icons.person_add
                                  : Icons.login,
                            ),
                      label: Text(
                        isSubmitting
                            ? 'Please wait...'
                            : isFirstSetup
                                ? 'Create Account'
                                : 'Login',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: green,
                        foregroundColor: Colors.white,
                        minimumSize:
                            const Size(double.infinity, 55),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Security Label
            const Row(
              mainAxisAlignment:
                  MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.security,
                  color: green,
                  size: 18,
                ),

                SizedBox(width: 8),

                Text(
                  'Authorized Administrators Only',
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Back to Homepage
            TextButton.icon(
              onPressed: isSubmitting
                  ? null
                  : () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Back to Homepage'),
            ),
          ],
        ),
      ),
    );
  }
}
