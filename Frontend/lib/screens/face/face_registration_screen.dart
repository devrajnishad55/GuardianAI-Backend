import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/services/face_service.dart';
import '../dashboard/dashboard_screen.dart';
import 'camera_service.dart';

class FaceRegistrationScreen extends StatefulWidget {
  const FaceRegistrationScreen({super.key});

  @override
  State<FaceRegistrationScreen> createState() =>
      _FaceRegistrationScreenState();
}

class _FaceRegistrationScreenState
    extends State<FaceRegistrationScreen> {
  bool loading = true;
  bool capturing = false;
  bool training = false;

  int capturedImages = 0;

  Timer? captureTimer;

  final FaceService faceService = FaceService();

  @override
  void initState() {
    super.initState();
    initializeCamera();
  }

  // =========================================================
  // INITIALIZE CAMERA
  // =========================================================

  Future<void> initializeCamera() async {
    try {
      await CameraService.initialize();

      if (!mounted) return;

      setState(() {
        loading = false;
      });

      startAutoCapture();
    } catch (e) {
      debugPrint(
        "Camera initialization error: $e",
      );

      if (!mounted) return;

      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Camera initialization failed: $e",
          ),
        ),
      );
    }
  }

  // =========================================================
  // AUTO CAPTURE
  // =========================================================

  Future<void> startAutoCapture() async {
    if (capturing || training) return;

    capturing = true;

    captureTimer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) async {
        // -----------------------------------------------------
        // Already captured 30 images
        // -----------------------------------------------------

        if (capturedImages >= 30) {
          timer.cancel();

          capturing = false;

          await trainFace();

          return;
        }

        // -----------------------------------------------------
        // Capture image
        // -----------------------------------------------------

        try {
          if (CameraService.controller == null ||
              !CameraService.controller!.value.isInitialized) {
            return;
          }

          final XFile image =
              await CameraService.controller!.takePicture();

          final dir = await getTemporaryDirectory();

          final file = File(
            "${dir.path}/owner_$capturedImages.jpg",
          );

          await File(image.path).copy(
            file.path,
          );

          // ---------------------------------------------------
          // Upload image to backend
          // ---------------------------------------------------

          final int count =
              await faceService.uploadFace(file);

          if (!mounted) return;

          setState(() {
            capturedImages = count;
          });

          debugPrint(
            "FACE IMAGE UPLOADED: $capturedImages / 30",
          );

          // ---------------------------------------------------
          // 30 images completed
          // ---------------------------------------------------

          if (capturedImages >= 30) {
            timer.cancel();

            capturing = false;

            await trainFace();
          }
        } catch (e) {
          debugPrint(
            "Face capture/upload error: $e",
          );
        }
      },
    );
  }

  // =========================================================
  // TRAIN FACE
  // =========================================================

  Future<void> trainFace() async {
    if (training) return;

    training = true;

    if (mounted) {
      setState(() {});
    }

    try {
      debugPrint(
        "========================================",
      );
      debugPrint(
        "STARTING FACE TRAINING",
      );
      debugPrint(
        "========================================",
      );

      final result = await faceService.trainModel();

      debugPrint(
        "========================================",
      );
      debugPrint(
        "FACE TRAINING API COMPLETED",
      );
      debugPrint(
        "TRAIN RESPONSE: $result",
      );
      debugPrint(
        "========================================",
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Face Registration & Training Completed",
          ),
        ),
      );

      debugPrint(
        "========================================",
      );
      debugPrint(
        "NAVIGATING TO DASHBOARD",
      );
      debugPrint(
        "========================================",
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const DashboardScreen(),
        ),
        (route) => false,
      );
    } catch (e) {
      debugPrint(
        "========================================",
      );
      debugPrint(
        "FACE TRAINING FAILED",
      );
      debugPrint(
        "ERROR: $e",
      );
      debugPrint(
        "========================================",
      );

      if (!mounted) return;

      setState(() {
        training = false;
        capturing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Face training failed: $e",
          ),
        ),
      );
    }
  }

  // =========================================================
  // DISPOSE
  // =========================================================

  @override
  void dispose() {
    captureTimer?.cancel();
    CameraService.dispose();

    super.dispose();
  }

  // =========================================================
  // UI
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Owner Face Registration",
        ),
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : training
              ? Center(
                  child: Column(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: const [
                      CircularProgressIndicator(),
                      SizedBox(height: 20),
                      Text(
                        "Training your face model...",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        "Please wait...",
                        style: TextStyle(
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    const SizedBox(height: 20),

                    const Text(
                      "Register Your Face",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    Expanded(
                      child:
                          CameraService.controller != null
                              ? CameraPreview(
                                  CameraService.controller!,
                                )
                              : const Center(
                                  child: Text(
                                    "Camera not available",
                                  ),
                                ),
                    ),

                    const SizedBox(height: 20),

                    Padding(
                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 20,
                      ),
                      child: LinearProgressIndicator(
                        value: capturedImages / 30,
                        minHeight: 10,
                      ),
                    ),

                    const SizedBox(height: 15),

                    Text(
                      "Progress : $capturedImages / 30",
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
    );
  }
}