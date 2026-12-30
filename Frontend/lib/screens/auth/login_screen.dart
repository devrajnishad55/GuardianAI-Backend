import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../core/services/auth_service.dart';
import '../../core/services/storage_service.dart';
import '../../core/services/user_service.dart';
import '../../models/login_model.dart';

import '../dashboard/dashboard_screen.dart';
import '../face/face_registration_screen.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';


class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
  });

  @override
  State<LoginScreen> createState() =>
      _LoginScreenState();
}


class _LoginScreenState
    extends State<LoginScreen> {

  // =========================================================
  // CONTROLLERS
  // =========================================================

  final TextEditingController emailController =
      TextEditingController();

  final TextEditingController passwordController =
      TextEditingController();


  // =========================================================
  // SERVICES
  // =========================================================

  final UserService userService =
      UserService();


  // =========================================================
  // STATE
  // =========================================================

  bool loading = false;

  bool obscurePassword = true;


  // =========================================================
  // LOGIN
  // =========================================================

  Future<void> login() async {

    FocusScope.of(context).unfocus();

    final email =
        emailController.text.trim();

    final password =
        passwordController.text;


    // -------------------------------------------------------
    // Validation
    // -------------------------------------------------------

    if (email.isEmpty ||
        password.isEmpty) {

      _showMessage(
        "Please fill all fields.",
      );

      return;
    }


    // Basic email validation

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

      // =====================================================
      // LOGIN REQUEST
      // =====================================================

      final model = LoginModel(
        email: email,
        password: password,
      );


      print(
        "========================================",
      );

      print(
        "GUARDIAN AI LOGIN REQUEST",
      );

      print(
        model.toJson(),
      );

      print(
        "========================================",
      );


      final response =
          await AuthService.login(
        model.toJson(),
      );


      print(
        "========================================",
      );

      print(
        "GUARDIAN AI LOGIN RESPONSE",
      );

      print(
        response.data,
      );

      print(
        "========================================",
      );


      // =====================================================
      // GET ACCESS TOKEN
      // =====================================================

      final token =
          response.data["access_token"];


      if (token == null ||
          token.toString().isEmpty) {

        throw Exception(
          "Access token not received.",
        );
      }


      print(
        "TOKEN RECEIVED SUCCESSFULLY",
      );


      // =====================================================
      // SAVE JWT TOKEN
      // =====================================================

      await StorageService.saveToken(
        token.toString(),
      );


      // =====================================================
      // GET LOGGED-IN USER ID
      // =====================================================

      final userId =
          await StorageService.getUserId();


      print(
        "LOGGED IN USER ID : $userId",
      );


      if (userId == null) {

        throw Exception(
          "User ID not found in login token.",
        );
      }


      // =====================================================
      // GET USER PROFILE
      // =====================================================

      final profileResponse =
          await userService.getProfile(
        userId,
      );


      print(
        "========================================",
      );

      print(
        "USER PROFILE",
      );

      print(
        profileResponse.data,
      );

      print(
        "========================================",
      );


      // =====================================================
      // CHECK FACE REGISTRATION
      // =====================================================

      final faceRegistered =
          profileResponse.data[
                  "face_registered"] ==
              true;


      print(
        "FACE REGISTERED : $faceRegistered",
      );


      if (!mounted) {
        return;
      }


      // =====================================================
      // NAVIGATION
      // =====================================================

      if (faceRegistered) {

        // ---------------------------------------------------
        // FACE ALREADY REGISTERED
        // ---------------------------------------------------

        print(
          "FACE REGISTERED → DASHBOARD",
        );


        Navigator.pushAndRemoveUntil(
          context,

          MaterialPageRoute(
            builder: (_) =>
                const DashboardScreen(),
          ),

          (route) => false,
        );

      } else {

        // ---------------------------------------------------
        // FACE NOT REGISTERED
        // ---------------------------------------------------

        print(
          "FACE NOT REGISTERED → FACE REGISTRATION",
        );


        Navigator.pushAndRemoveUntil(
          context,

          MaterialPageRoute(
            builder: (_) =>
                const FaceRegistrationScreen(),
          ),

          (route) => false,
        );
      }

    } on DioException catch (e) {

      // =====================================================
      // DIO ERROR
      // =====================================================

      print(
        "========================================",
      );

      print(
        "LOGIN DIO ERROR",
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
          "Login failed.";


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

      // =====================================================
      // GENERAL ERROR
      // =====================================================

      print(
        "========================================",
      );

      print(
        "LOGIN ERROR",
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
  // FORGOT PASSWORD
  // =========================================================

  void openForgotPassword() {

    Navigator.push(
      context,

      MaterialPageRoute(
        builder: (_) =>
            const ForgotPasswordScreen(),
      ),
    );
  }


  // =========================================================
  // REGISTER
  // =========================================================

  void openRegister() {

    Navigator.push(
      context,

      MaterialPageRoute(
        builder: (_) =>
            const RegisterScreen(),
      ),
    );
  }


  // =========================================================
  // MESSAGE
  // =========================================================

  void _showMessage(
    String message,
  ) {

    ScaffoldMessenger.of(context)
        .hideCurrentSnackBar();


    ScaffoldMessenger.of(context).showSnackBar(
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

    passwordController.dispose();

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
              // LOGO / ICON
              // =================================================

              const SizedBox(
                height: 20,
              ),


              Center(

                child: Container(

                  width: 90,

                  height: 90,

                  decoration: BoxDecoration(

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

                "Welcome Back",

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


              Text(

                "Sign in to continue protecting your device.",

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
                height: 40,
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
                    TextInputAction.done,

                onSubmitted: (_) {

                  if (!loading) {
                    login();
                  }
                },

                decoration:
                    InputDecoration(

                  labelText:
                      "Password",

                  hintText:
                      "Enter your password",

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
                height: 10,
              ),


              // =================================================
              // FORGOT PASSWORD
              // =================================================

              Align(

                alignment:
                    Alignment.centerRight,

                child: TextButton(

                  onPressed:
                      loading
                          ? null
                          : openForgotPassword,

                  child: const Text(
                    "Forgot Password?",
                  ),
                ),
              ),


              const SizedBox(
                height: 10,
              ),


              // =================================================
              // LOGIN BUTTON
              // =================================================

              SizedBox(

                height: 54,

                child: ElevatedButton(

                  onPressed:
                      loading
                          ? null
                          : login,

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
                                strokeWidth:
                                    2.5,
                              ),
                            )

                          : const Text(

                              "Login",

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
                height: 24,
              ),


              // =================================================
              // REGISTER
              // =================================================

              Row(

                mainAxisAlignment:
                    MainAxisAlignment.center,

                children: [

                  Text(
                    "Don't have an account?",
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
                            : openRegister,

                    child:
                        const Text(
                      "Create Account",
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
                height: 20,
              ),


              // =================================================
              // SECURITY MESSAGE
              // =================================================

              Row(

                mainAxisAlignment:
                    MainAxisAlignment.center,

                children: [

                  Icon(

                    Icons
                        .verified_user_outlined,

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
            ],
          ),
        ),
      ),
    );
  }
}