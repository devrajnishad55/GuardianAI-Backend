import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../core/services/auth_service.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({
    super.key,
  });

  @override
  State<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState
    extends State<ForgotPasswordScreen> {
  // =========================================================
  // CONTROLLER
  // =========================================================

  final TextEditingController emailController =
      TextEditingController();

  // =========================================================
  // STATE
  // =========================================================

  bool loading = false;

  // =========================================================
  // SEND RESET EMAIL
  // =========================================================

  Future<void> sendResetLink() async {
    FocusScope.of(context).unfocus();

    final email =
        emailController.text.trim();

    // ---------------------------------------------------------
    // VALIDATION
    // ---------------------------------------------------------

    if (email.isEmpty) {
      _showMessage(
        "Please enter your email address.",
      );

      return;
    }

    if (!email.contains("@") ||
        !email.contains(".")) {
      _showMessage(
        "Please enter a valid email address.",
      );

      return;
    }

    setState(() {
      loading = true;
    });

    try {
      // =======================================================
      // FORGOT PASSWORD REQUEST
      // =======================================================

      print(
        "========================================",
      );

      print(
        "GUARDIAN AI FORGOT PASSWORD REQUEST",
      );

      print(
        "EMAIL : $email",
      );

      print(
        "========================================",
      );

      final response =
          await AuthService.forgotPassword(
        email,
      );

      // =======================================================
      // RESPONSE
      // =======================================================

      print(
        "========================================",
      );

      print(
        "FORGOT PASSWORD RESPONSE",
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
              : "If this email is registered, a password reset link has been sent.";

      // =======================================================
      // SUCCESS MESSAGE
      // =======================================================

      await showDialog(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            icon: Icon(
              Icons.mark_email_read_outlined,
              size: 55,
              color:
                  Theme.of(context)
                      .colorScheme
                      .primary,
            ),
            title: const Text(
              "Check Your Email",
            ),
            content: Text(
              message,
              textAlign:
                  TextAlign.center,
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
                    "OK",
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

      // Clear email after successful request.
      emailController.clear();

    } on DioException catch (e) {
      // =======================================================
      // DIO ERROR
      // =======================================================

      print(
        "========================================",
      );

      print(
        "FORGOT PASSWORD DIO ERROR",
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
          "Unable to send password reset request.";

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
        "FORGOT PASSWORD ERROR",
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
    emailController.dispose();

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
          "Forgot Password",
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
                    Icons.lock_reset,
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
                "Forgot Password?",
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

              // =================================================
              // DESCRIPTION
              // =================================================

              Text(
                "Enter the email address associated with your Guardian AI account. We'll send you instructions to reset your password.",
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
              // EMAIL FIELD
              // =================================================

              TextField(
                controller:
                    emailController,

                keyboardType:
                    TextInputType.emailAddress,

                textInputAction:
                    TextInputAction.done,

                onSubmitted: (_) {
                  if (!loading) {
                    sendResetLink();
                  }
                },

                decoration:
                    InputDecoration(
                  labelText:
                      "Email",

                  hintText:
                      "Enter your email",

                  prefixIcon:
                      const Icon(
                    Icons
                        .email_outlined,
                  ),

                  border:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius
                            .circular(
                      14,
                    ),
                  ),

                  enabledBorder:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius
                            .circular(
                      14,
                    ),
                  ),

                  focusedBorder:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius
                            .circular(
                      14,
                    ),

                    borderSide:
                        BorderSide(
                      color: theme
                          .colorScheme
                          .primary,

                      width: 2,
                    ),
                  ),
                ),
              ),

              const SizedBox(
                height: 24,
              ),

              // =================================================
              // SEND BUTTON
              // =================================================

              SizedBox(
                height: 54,

                child:
                    ElevatedButton(
                  onPressed:
                      loading
                          ? null
                          : sendResetLink,

                  style:
                      ElevatedButton
                          .styleFrom(
                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius
                              .circular(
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
                          "Send Reset Link",

                          style:
                              TextStyle(
                            fontSize: 16,
                            fontWeight:
                                FontWeight
                                    .bold,
                          ),
                        ),
                ),
              ),

              const SizedBox(
                height: 28,
              ),

              // =================================================
              // INFORMATION CARD
              // =================================================

              Container(
                padding:
                    const EdgeInsets.all(
                  16,
                ),

                decoration:
                    BoxDecoration(
                  borderRadius:
                      BorderRadius
                          .circular(
                    14,
                  ),

                  color: Colors
                      .grey
                      .shade100,
                ),

                child: Row(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,

                  children: [
                    Icon(
                      Icons
                          .info_outline,
                      size: 22,
                      color: theme
                          .colorScheme
                          .primary,
                    ),

                    const SizedBox(
                      width: 12,
                    ),

                    Expanded(
                      child: Text(
                        "The password reset link is valid for a limited time. Please check your inbox and spam folder.",
                        style:
                            TextStyle(
                          color: Colors
                              .grey
                              .shade700,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(
                height: 30,
              ),

              // =================================================
              // BACK TO LOGIN
              // =================================================

              TextButton.icon(
                onPressed: loading
                    ? null
                    : () {
                        Navigator.pop(
                          context,
                        );
                      },

                icon: const Icon(
                  Icons
                      .arrow_back,
                ),

                label: const Text(
                  "Back to Login",
                ),
              ),

              const SizedBox(
                height: 15,
              ),

              // =================================================
              // SECURITY MESSAGE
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