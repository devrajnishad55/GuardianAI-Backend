import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../core/services/auth_service.dart';
import '../../models/register_model.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
  });

  @override
  State<RegisterScreen> createState() =>
      _RegisterScreenState();
}

class _RegisterScreenState
    extends State<RegisterScreen> {

  // =========================================================
  // CONTROLLERS
  // =========================================================

  final TextEditingController fullNameController =
      TextEditingController();

  final TextEditingController emailController =
      TextEditingController();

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
  // REGISTER
  // =========================================================

  Future<void> register() async {

    FocusScope.of(context).unfocus();

    final fullName =
        fullNameController.text.trim();

    final email =
        emailController.text.trim();

    final password =
        passwordController.text;

    final confirmPassword =
        confirmPasswordController.text;


    // =======================================================
    // EMPTY VALIDATION
    // =======================================================

    if (fullName.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {

      _showMessage(
        "Please fill all fields.",
      );

      return;
    }


    // =======================================================
    // NAME VALIDATION
    // =======================================================

    if (fullName.length < 2) {

      _showMessage(
        "Please enter a valid full name.",
      );

      return;
    }


    // =======================================================
    // EMAIL VALIDATION
    // =======================================================

    final emailRegex = RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    );

    if (!emailRegex.hasMatch(email)) {

      _showMessage(
        "Please enter a valid email address.",
      );

      return;
    }


    // =======================================================
    // PASSWORD VALIDATION
    // =======================================================

    if (password.length < 6) {

      _showMessage(
        "Password must be at least 6 characters.",
      );

      return;
    }


    // =======================================================
    // CONFIRM PASSWORD
    // =======================================================

    if (password != confirmPassword) {

      _showMessage(
        "Passwords do not match.",
      );

      return;
    }


    // =======================================================
    // START LOADING
    // =======================================================

    setState(() {
      loading = true;
    });


    try {

      // =====================================================
      // REGISTER MODEL
      // =====================================================

      final model = RegisterModel(
        fullName: fullName,
        email: email,
        password: password,
      );


      print(
        "========================================",
      );

      print(
        "GUARDIAN AI REGISTER REQUEST",
      );

      print(
        model.toJson(),
      );

      print(
        "========================================",
      );


      // =====================================================
      // REGISTER API
      // =====================================================

      final response =
          await AuthService.register(
        model.toJson(),
      );


      print(
        "========================================",
      );

      print(
        "GUARDIAN AI REGISTER RESPONSE",
      );

      print(
        response.data,
      );

      print(
        "========================================",
      );


      // =====================================================
      // SUCCESS
      // =====================================================

      if (!mounted) return;


      _showMessage(
        "Registration successful. Please login.",
      );


      // =====================================================
      // CLEAR FIELDS
      // =====================================================

      fullNameController.clear();
      emailController.clear();
      passwordController.clear();
      confirmPasswordController.clear();


      // =====================================================
      // GO TO LOGIN
      // =====================================================

      await Future.delayed(
        const Duration(
          milliseconds: 500,
        ),
      );


      if (!mounted) return;


      Navigator.pushAndRemoveUntil(
        context,

        MaterialPageRoute(
          builder: (_) =>
              const LoginScreen(),
        ),

        (route) => false,
      );

    }


    // =======================================================
    // DIO ERROR
    // =======================================================

    on DioException catch (e) {

      print(
        "========================================",
      );

      print(
        "REGISTER DIO ERROR",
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


      if (!mounted) return;


      String message =
          "Registration failed.";


      final data =
          e.response?.data;


      if (data is Map &&
          data["detail"] != null) {

        message =
            data["detail"].toString();

      } else if (
          e.message != null &&
          e.message!.isNotEmpty) {

        message =
            e.message!;
      }


      _showMessage(
        message,
      );
    }


    // =======================================================
    // GENERAL ERROR
    // =======================================================

    catch (e) {

      print(
        "========================================",
      );

      print(
        "REGISTER ERROR",
      );

      print(
        e,
      );

      print(
        "========================================",
      );


      if (!mounted) return;


      _showMessage(
        e.toString(),
      );
    }


    // =======================================================
    // STOP LOADING
    // =======================================================

    finally {

      if (mounted) {

        setState(() {
          loading = false;
        });
      }
    }
  }


  // =========================================================
  // SHOW MESSAGE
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
  // OPEN LOGIN
  // =========================================================

  void openLogin() {

    if (loading) return;


    Navigator.pushReplacement(
      context,

      MaterialPageRoute(
        builder: (_) =>
            const LoginScreen(),
      ),
    );
  }


  // =========================================================
  // DISPOSE
  // =========================================================

  @override
  void dispose() {

    fullNameController.dispose();

    emailController.dispose();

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

      body: SafeArea(

        child: SingleChildScrollView(

          keyboardDismissBehavior:
              ScrollViewKeyboardDismissBehavior.onDrag,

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
              // TOP SPACING
              // =================================================

              const SizedBox(
                height: 20,
              ),


              // =================================================
              // GUARDIAN ICON
              // =================================================

              Center(

                child: Container(

                  width: 90,

                  height: 90,

                  decoration:
                      BoxDecoration(

                    borderRadius:
                        BorderRadius.circular(
                      28,
                    ),

                    color:
                        theme.colorScheme.primary
                            .withOpacity(
                      0.12,
                    ),
                  ),

                  child: Icon(

                    Icons.security,

                    size: 48,

                    color:
                        theme.colorScheme.primary,
                  ),
                ),
              ),


              const SizedBox(
                height: 24,
              ),


              // =================================================
              // TITLE
              // =================================================

              Text(

                "Create Account",

                textAlign:
                    TextAlign.center,

                style:
                    theme.textTheme.headlineMedium
                        ?.copyWith(

                  fontWeight:
                      FontWeight.bold,
                ),
              ),


              const SizedBox(
                height: 8,
              ),


              // =================================================
              // SUBTITLE
              // =================================================

              Text(

                "Create your Guardian AI account to protect your device.",

                textAlign:
                    TextAlign.center,

                style:
                    theme.textTheme.bodyMedium
                        ?.copyWith(

                  color:
                      Colors.grey.shade600,
                ),
              ),


              const SizedBox(
                height: 38,
              ),


              // =================================================
              // FULL NAME
              // =================================================

              TextField(

                controller:
                    fullNameController,

                textInputAction:
                    TextInputAction.next,

                decoration:
                    InputDecoration(

                  labelText:
                      "Full Name",

                  hintText:
                      "Enter your full name",

                  prefixIcon:
                      const Icon(
                    Icons.person_outline,
                  ),

                  border:
                      OutlineInputBorder(

                    borderRadius:
                        BorderRadius.circular(
                      14,
                    ),
                  ),

                  enabledBorder:
                      OutlineInputBorder(

                    borderRadius:
                        BorderRadius.circular(
                      14,
                    ),
                  ),

                  focusedBorder:
                      OutlineInputBorder(

                    borderRadius:
                        BorderRadius.circular(
                      14,
                    ),

                    borderSide:
                        BorderSide(

                      color:
                          theme.colorScheme.primary,

                      width: 2,
                    ),
                  ),
                ),
              ),


              const SizedBox(
                height: 18,
              ),


              // =================================================
              // EMAIL
              // =================================================

              TextField(

                controller:
                    emailController,

                keyboardType:
                    TextInputType.emailAddress,

                textInputAction:
                    TextInputAction.next,

                decoration:
                    InputDecoration(

                  labelText:
                      "Email",

                  hintText:
                      "Enter your email",

                  prefixIcon:
                      const Icon(
                    Icons.email_outlined,
                  ),

                  border:
                      OutlineInputBorder(

                    borderRadius:
                        BorderRadius.circular(
                      14,
                    ),
                  ),

                  enabledBorder:
                      OutlineInputBorder(

                    borderRadius:
                        BorderRadius.circular(
                      14,
                    ),
                  ),

                  focusedBorder:
                      OutlineInputBorder(

                    borderRadius:
                        BorderRadius.circular(
                      14,
                    ),

                    borderSide:
                        BorderSide(

                      color:
                          theme.colorScheme.primary,

                      width: 2,
                    ),
                  ),
                ),
              ),


              const SizedBox(
                height: 18,
              ),


              // =================================================
              // PASSWORD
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
                      "Password",

                  hintText:
                      "Create a password",

                  prefixIcon:
                      const Icon(
                    Icons.lock_outline,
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
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),

                  border:
                      OutlineInputBorder(

                    borderRadius:
                        BorderRadius.circular(
                      14,
                    ),
                  ),

                  enabledBorder:
                      OutlineInputBorder(

                    borderRadius:
                        BorderRadius.circular(
                      14,
                    ),
                  ),

                  focusedBorder:
                      OutlineInputBorder(

                    borderRadius:
                        BorderRadius.circular(
                      14,
                    ),

                    borderSide:
                        BorderSide(

                      color:
                          theme.colorScheme.primary,

                      width: 2,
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
                    register();
                  }
                },

                decoration:
                    InputDecoration(

                  labelText:
                      "Confirm Password",

                  hintText:
                      "Re-enter your password",

                  prefixIcon:
                      const Icon(
                    Icons.lock_outline,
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
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),

                  border:
                      OutlineInputBorder(

                    borderRadius:
                        BorderRadius.circular(
                      14,
                    ),
                  ),

                  enabledBorder:
                      OutlineInputBorder(

                    borderRadius:
                        BorderRadius.circular(
                      14,
                    ),
                  ),

                  focusedBorder:
                      OutlineInputBorder(

                    borderRadius:
                        BorderRadius.circular(
                      14,
                    ),

                    borderSide:
                        BorderSide(

                      color:
                          theme.colorScheme.primary,

                      width: 2,
                    ),
                  ),
                ),
              ),


              const SizedBox(
                height: 28,
              ),


              // =================================================
              // REGISTER BUTTON
              // =================================================

              SizedBox(

                height: 54,

                child: ElevatedButton(

                  onPressed:
                      loading
                          ? null
                          : register,

                  style:
                      ElevatedButton.styleFrom(

                    shape:
                        RoundedRectangleBorder(

                      borderRadius:
                          BorderRadius.circular(
                        14,
                      ),
                    ),
                  ),

                  child:

                      loading

                          ? const SizedBox(

                              width: 24,

                              height: 24,

                              child:
                                  CircularProgressIndicator(
                                strokeWidth: 2.5,
                              ),
                            )

                          : const Text(

                              "Create Account",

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
                height: 28,
              ),


              // =================================================
              // DIVIDER
              // =================================================

              Row(

                children: [

                  Expanded(
                    child:
                        Divider(
                      color:
                          Colors.grey.shade300,
                    ),
                  ),

                  Padding(

                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 12,
                    ),

                    child: Text(

                      "OR",

                      style:
                          TextStyle(
                        color:
                            Colors.grey.shade600,
                      ),
                    ),
                  ),

                  Expanded(
                    child:
                        Divider(
                      color:
                          Colors.grey.shade300,
                    ),
                  ),
                ],
              ),


              const SizedBox(
                height: 22,
              ),


              // =================================================
              // LOGIN LINK
              // =================================================

              Row(

                mainAxisAlignment:
                    MainAxisAlignment.center,

                children: [

                  Text(

                    "Already have an account?",

                    style:
                        TextStyle(
                      color:
                          Colors.grey.shade700,
                    ),
                  ),

                  TextButton(

                    onPressed:
                        loading
                            ? null
                            : openLogin,

                    child:

                        const Text(

                      "Login",

                      style:
                          TextStyle(

                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),


              const SizedBox(
                height: 18,
              ),


              // =================================================
              // SECURITY MESSAGE
              // =================================================

              Row(

                mainAxisAlignment:
                    MainAxisAlignment.center,

                children: [

                  Icon(

                    Icons.verified_user_outlined,

                    size: 17,

                    color:
                        Colors.grey.shade600,
                  ),

                  const SizedBox(
                    width: 6,
                  ),

                  Text(

                    "Protected by Guardian AI",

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
                height: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}