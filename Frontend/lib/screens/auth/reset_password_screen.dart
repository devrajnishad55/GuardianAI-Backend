import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../core/services/auth_service.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String token;

  const ResetPasswordScreen({
    super.key,
    required this.token,
  });

  @override
  State<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState
    extends State<ResetPasswordScreen> {
  // =========================================================
  // CONTROLLERS
  // =========================================================

  final TextEditingController passwordController =
      TextEditingController();

  final TextEditingController confirmPasswordController =
      TextEditingController();

  // =========================================================
  // STATE
  // =========================================================

  bool loading = false;

  bool obscurePassword = true;

  bool obscureConfirmPassword = true;

  // =========================================================
  // RESET PASSWORD
  // =========================================================

  Future<void> resetPassword() async {
    FocusScope.of(context).unfocus();

    final password =
        passwordController.text;

    final confirmPassword =
        confirmPasswordController.text;

    // =======================================================
    // VALIDATION
    // =======================================================

    if (password.isEmpty ||
        confirmPassword.isEmpty) {
      _showMessage(
        "Please fill all fields.",
      );

      return;
    }

    if (password.length < 6) {
      _showMessage(
        "Password must be at least 6 characters.",
      );

      return;
    }

    if (password != confirmPassword) {
      _showMessage(
        "Passwords do not match.",
      );

      return;
    }

    if (widget.token.trim().isEmpty) {
      _showMessage(
        "Invalid or missing reset token.",
      );

      return;
    }

    setState(() {
      loading = true;
    });

    try {
      // =======================================================
      // RESET PASSWORD REQUEST
      // =======================================================

      print(
        "========================================",
      );

      print(
        "GUARDIAN AI RESET PASSWORD REQUEST",
      );

      print(
        "========================================",
      );

      final response =
          await AuthService.resetPassword(
        widget.token,
        password,
      );

      // =======================================================
      // RESPONSE
      // =======================================================

      print(
        "========================================",
      );

      print(
        "RESET PASSWORD RESPONSE",
      );

      print(
        response.data,
      );

      print(
        "========================================",
      );

      if (!mounted) {
        return;
      }

      final message =
          response.data is Map &&
                  response.data["message"] != null
              ? response.data["message"].toString()
              : "Password reset successfully.";

      // =======================================================
      // SUCCESS
      // =======================================================

      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            icon: const Icon(
              Icons.check_circle_outline,
              size: 60,
              color: Colors.green,
            ),
            title: const Text(
              "Password Reset Successful",
            ),
            content: Text(
              message,
              textAlign: TextAlign.center,
            ),
            actions: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(
                      dialogContext,
                    );
                  },
                  child: const Text(
                    "Go to Login",
                  ),
                ),
              ),
            ],
          );
        },
      );

      if (!mounted) {
        return;
      }

      // Go back to login.
      Navigator.popUntil(
        context,
        (route) => route.isFirst,
      );

    } on DioException catch (e) {
      // =======================================================
      // DIO ERROR
      // =======================================================

      print(
        "========================================",
      );

      print(
        "RESET PASSWORD DIO ERROR",
      );

      print(
        "STATUS : ${e.response?.statusCode}",
      );

      print(
        "DATA   : ${e.response?.data}",
      );

      print(
        "MESSAGE: ${e.message}",
      );

      print(
        "========================================",
      );

      if (!mounted) {
        return;
      }

      String message =
          "Unable to reset password.";

      final data =
          e.response?.data;

      if (data is Map &&
          data["detail"] != null) {
        message =
            data["detail"].toString();
      } else if (data != null) {
        message =
            data.toString();
      } else if (e.message != null) {
        message =
            e.message!;
      }

      _showMessage(
        message,
      );

    } catch (e) {
      // =======================================================
      // GENERAL ERROR
      // =======================================================

      print(
        "========================================",
      );

      print(
        "RESET PASSWORD ERROR",
      );

      print(
        e,
      );

      print(
        "========================================",
      );

      if (!mounted) {
        return;
      }

      _showMessage(
        e.toString(),
      );

    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  // =========================================================
  // MESSAGE
  // =========================================================

  void _showMessage(
    String message,
  ) {
    ScaffoldMessenger.of(context)
        .hideCurrentSnackBar();

    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content: Text(
          message,
        ),
        behavior:
            SnackBarBehavior.floating,
      ),
    );
  }

  // =========================================================
  // DISPOSE
  // =========================================================

  @override
  void dispose() {
    passwordController.dispose();

    confirmPasswordController.dispose();

    super.dispose();
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(
    BuildContext context,
  ) {
    final theme =
        Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Reset Password",
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding:
              const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 30,
          ),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.stretch,

            children: [
              // =================================================
              // ICON
              // =================================================

              const SizedBox(
                height: 20,
              ),

              Center(
                child: Container(
                  width: 95,
                  height: 95,

                  decoration:
                      BoxDecoration(
                    borderRadius:
                        BorderRadius.circular(
                      30,
                    ),

                    color: theme
                        .colorScheme
                        .primary
                        .withOpacity(
                      0.12,
                    ),
                  ),

                  child: Icon(
                    Icons
                        .lock_reset,
                    size: 52,
                    color: theme
                        .colorScheme
                        .primary,
                  ),
                ),
              ),

              const SizedBox(
                height: 28,
              ),

              // =================================================
              // TITLE
              // =================================================

              Text(
                "Create New Password",
                textAlign:
                    TextAlign.center,

                style: theme
                    .textTheme
                    .headlineMedium
                    ?.copyWith(
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(
                height: 10,
              ),

              Text(
                "Enter a new password for your Guardian AI account.",
                textAlign:
                    TextAlign.center,

                style: theme
                    .textTheme
                    .bodyMedium
                    ?.copyWith(
                  color:
                      Colors.grey.shade600,
                  height: 1.5,
                ),
              ),

              const SizedBox(
                height: 35,
              ),

              // =================================================
              // NEW PASSWORD
              // =================================================

              TextField(
                controller:
                    passwordController,

                obscureText:
                    obscurePassword,

                textInputAction:
                    TextInputAction.next,

                decoration:
                    InputDecoration(
                  labelText:
                      "New Password",

                  hintText:
                      "Enter new password",

                  prefixIcon:
                      const Icon(
                    Icons
                        .lock_outline,
                  ),

                  suffixIcon:
                      IconButton(
                    onPressed: () {
                      setState(() {
                        obscurePassword =
                            !obscurePassword;
                      });
                    },
                    icon: Icon(
                      obscurePassword
                          ? Icons
                              .visibility_outlined
                          : Icons
                              .visibility_off_outlined,
                    ),
                  ),

                  border:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(
                      14,
                    ),
                  ),
                ),
              ),

              const SizedBox(
                height: 18,
              ),

              // =================================================
              // CONFIRM PASSWORD
              // =================================================

              TextField(
                controller:
                    confirmPasswordController,

                obscureText:
                    obscureConfirmPassword,

                textInputAction:
                    TextInputAction.done,

                onSubmitted: (_) {
                  if (!loading) {
                    resetPassword();
                  }
                },

                decoration:
                    InputDecoration(
                  labelText:
                      "Confirm Password",

                  hintText:
                      "Re-enter new password",

                  prefixIcon:
                      const Icon(
                    Icons
                        .lock_outline,
                  ),

                  suffixIcon:
                      IconButton(
                    onPressed: () {
                      setState(() {
                        obscureConfirmPassword =
                            !obscureConfirmPassword;
                      });
                    },
                    icon: Icon(
                      obscureConfirmPassword
                          ? Icons
                              .visibility_outlined
                          : Icons
                              .visibility_off_outlined,
                    ),
                  ),

                  border:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(
                      14,
                    ),
                  ),
                ),
              ),

              const SizedBox(
                height: 12,
              ),

              // =================================================
              // PASSWORD REQUIREMENT
              // =================================================

              Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 17,
                    color:
                        Colors.grey.shade600,
                  ),

                  const SizedBox(
                    width: 6,
                  ),

                  Text(
                    "Password must contain at least 6 characters.",
                    style:
                        TextStyle(
                      fontSize: 12,
                      color:
                          Colors.grey.shade600,
                    ),
                  ),
                ],
              ),

              const SizedBox(
                height: 28,
              ),

              // =================================================
              // RESET BUTTON
              // =================================================

              SizedBox(
                height: 54,

                child:
                    ElevatedButton(
                  onPressed:
                      loading
                          ? null
                          : resetPassword,

                  style:
                      ElevatedButton
                          .styleFrom(
                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(
                        14,
                      ),
                    ),
                  ),

                  child: loading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child:
                              CircularProgressIndicator(
                            strokeWidth:
                                2.5,
                          ),
                        )
                      : const Text(
                          "Reset Password",
                          style:
                              TextStyle(
                            fontSize: 16,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                ),
              ),

              const SizedBox(
                height: 30,
              ),

              // =================================================
              // SECURITY
              // =================================================

              Row(
                mainAxisAlignment:
                    MainAxisAlignment
                        .center,

                children: [
                  Icon(
                    Icons
                        .verified_user_outlined,
                    size: 17,
                    color: Colors
                        .grey
                        .shade600,
                  ),

                  const SizedBox(
                    width: 6,
                  ),

                  Text(
                    "Protected by Guardian AI",
                    style:
                        TextStyle(
                      fontSize: 12,
                      color: Colors
                          .grey
                          .shade600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}