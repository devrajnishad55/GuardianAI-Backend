package com.example.guardian_mobile_new

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.util.Log
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    companion object {

        private const val CHANNEL =
            "guardian_ai/native_camera"

        private const val TAG =
            "GuardianMainActivity"

        // =====================================================
        // LOCATION PERMISSION REQUEST
        // =====================================================

        private const val LOCATION_PERMISSION_REQUEST_CODE =
            1001
    }

    // =========================================================
    // LOCATION PERMISSION RESULT CALLBACK
    // =========================================================

    private var pendingLocationPermissionResult:
            MethodChannel.Result? = null

    // =========================================================
    // FLUTTER ENGINE
    // =========================================================

    override fun configureFlutterEngine(
        flutterEngine: FlutterEngine
    ) {
        super.configureFlutterEngine(
            flutterEngine
        )

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).setMethodCallHandler { call, result ->

            when (call.method) {

                // =====================================================
                // START NATIVE CAMERA
                // =====================================================

                "startNativeCamera" -> {

                    try {

                        // =================================================
                        // USER ID
                        // =================================================

                        val userId =
                            call.argument<Int>(
                                "userId"
                            )

                        // =================================================
                        // AUTH TOKEN
                        // =================================================

                        val token =
                            call.argument<String>(
                                "token"
                            )

                        Log.d(
                            TAG,
                            "========================================"
                        )

                        Log.d(
                            TAG,
                            "START NATIVE CAMERA REQUEST"
                        )

                        Log.d(
                            TAG,
                            "User ID: $userId"
                        )

                        Log.d(
                            TAG,
                            "Token received: ${!token.isNullOrBlank()}"
                        )

                        Log.d(
                            TAG,
                            "========================================"
                        )

                        // =================================================
                        // VALIDATE USER
                        // =================================================

                        if (userId == null) {

                            Log.e(
                                TAG,
                                "User ID is null"
                            )

                            result.error(
                                "INVALID_USER",
                                "User ID is required",
                                null
                            )

                            return@setMethodCallHandler
                        }

                        // =================================================
                        // VALIDATE TOKEN
                        // =================================================

                        if (token.isNullOrBlank()) {

                            Log.e(
                                TAG,
                                "Authentication token is null or empty"
                            )

                            result.error(
                                "INVALID_TOKEN",
                                "Authentication token is required",
                                null
                            )

                            return@setMethodCallHandler
                        }

                        // =================================================
                        // CHECK LOCATION PERMISSION
                        // =================================================

                        if (!hasLocationPermission()) {

                            Log.d(
                                TAG,
                                "========================================"
                            )

                            Log.d(
                                TAG,
                                "LOCATION PERMISSION NOT GRANTED"
                            )

                            Log.d(
                                TAG,
                                "Requesting runtime location permission..."
                            )

                            Log.d(
                                TAG,
                                "========================================"
                            )

                            // Save result so we can respond after
                            // permission request is completed.

                            pendingLocationPermissionResult =
                                result

                            // Save the information needed after
                            // permission is granted.

                            pendingUserId =
                                userId

                            pendingAuthToken =
                                token

                            requestLocationPermission()

                            return@setMethodCallHandler
                        }

                        // =================================================
                        // LOCATION PERMISSION ALREADY GRANTED
                        // =================================================

                        Log.d(
                            TAG,
                            "Location permission already granted."
                        )

                        startGuardianCameraService(
                            userId,
                            token,
                            result
                        )

                    } catch (
                        e: SecurityException
                    ) {

                        Log.e(
                            TAG,
                            "SecurityException while starting camera service",
                            e
                        )

                        result.error(
                            "SERVICE_SECURITY_ERROR",
                            e.message,
                            null
                        )

                    } catch (
                        e: Exception
                    ) {

                        Log.e(
                            TAG,
                            "Exception while starting camera service",
                            e
                        )

                        result.error(
                            "SERVICE_START_ERROR",
                            e.message,
                            null
                        )
                    }
                }

                // =====================================================
                // STOP NATIVE CAMERA
                // =====================================================

                "stopNativeCamera" -> {

                    try {

                        Log.d(
                            TAG,
                            "========================================"
                        )

                        Log.d(
                            TAG,
                            "STOP NATIVE CAMERA REQUEST"
                        )

                        Log.d(
                            TAG,
                            "========================================"
                        )

                        val intent =
                            Intent(
                                this,
                                GuardianCameraService::class.java
                            ).apply {

                                action =
                                    GuardianCameraService.ACTION_STOP
                            }

                        startService(
                            intent
                        )

                        Log.d(
                            TAG,
                            "GuardianCameraService stop command sent"
                        )

                        result.success(true)

                    } catch (
                        e: Exception
                    ) {

                        Log.e(
                            TAG,
                            "Exception while stopping camera service",
                            e
                        )

                        result.error(
                            "SERVICE_STOP_ERROR",
                            e.message,
                            null
                        )
                    }
                }

                // =====================================================
                // UNKNOWN METHOD
                // =====================================================

                else -> {

                    result.notImplemented()
                }
            }
        }
    }

    // =========================================================
    // PENDING USER DATA
    // =========================================================

    private var pendingUserId: Int? = null

    private var pendingAuthToken: String? = null

    // =========================================================
    // CHECK LOCATION PERMISSION
    // =========================================================

    private fun hasLocationPermission(): Boolean {

        val fineGranted =
            ContextCompat.checkSelfPermission(
                this,
                Manifest.permission.ACCESS_FINE_LOCATION
            ) == PackageManager.PERMISSION_GRANTED

        val coarseGranted =
            ContextCompat.checkSelfPermission(
                this,
                Manifest.permission.ACCESS_COARSE_LOCATION
            ) == PackageManager.PERMISSION_GRANTED

        Log.d(
            TAG,
            "Fine location permission: $fineGranted"
        )

        Log.d(
            TAG,
            "Coarse location permission: $coarseGranted"
        )

        return fineGranted || coarseGranted
    }

    // =========================================================
    // REQUEST LOCATION PERMISSION
    // =========================================================

    private fun requestLocationPermission() {

        val permissions =
            if (
                Build.VERSION.SDK_INT >=
                Build.VERSION_CODES.S
            ) {

                arrayOf(
                    Manifest.permission.ACCESS_FINE_LOCATION,
                    Manifest.permission.ACCESS_COARSE_LOCATION
                )

            } else {

                arrayOf(
                    Manifest.permission.ACCESS_FINE_LOCATION,
                    Manifest.permission.ACCESS_COARSE_LOCATION
                )
            }

        ActivityCompat.requestPermissions(
            this,
            permissions,
            LOCATION_PERMISSION_REQUEST_CODE
        )
    }

    // =========================================================
    // LOCATION PERMISSION RESULT
    // =========================================================

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<String>,
        grantResults: IntArray
    ) {

        super.onRequestPermissionsResult(
            requestCode,
            permissions,
            grantResults
        )

        if (
            requestCode !=
            LOCATION_PERMISSION_REQUEST_CODE
        ) {
            return
        }

        Log.d(
            TAG,
            "========================================"
        )

        Log.d(
            TAG,
            "LOCATION PERMISSION RESULT"
        )

        Log.d(
            TAG,
            "========================================"
        )

        // =====================================================
        // CHECK PERMISSION AGAIN
        // =====================================================

        if (hasLocationPermission()) {

            Log.d(
                TAG,
                "LOCATION PERMISSION GRANTED"
            )

            val userId =
                pendingUserId

            val token =
                pendingAuthToken

            val result =
                pendingLocationPermissionResult

            // Clear pending data first.

            pendingUserId = null

            pendingAuthToken = null

            pendingLocationPermissionResult = null

            // =================================================
            // START SERVICE
            // =================================================

            if (
                userId != null &&
                !token.isNullOrBlank() &&
                result != null
            ) {

                startGuardianCameraService(
                    userId,
                    token,
                    result
                )

            } else {

                Log.e(
                    TAG,
                    "Pending user/token/result missing after permission."
                )

                result?.error(
                    "PERMISSION_FLOW_ERROR",
                    "Unable to continue after location permission.",
                    null
                )
            }

        } else {

            Log.e(
                TAG,
                "LOCATION PERMISSION DENIED"
            )

            val result =
                pendingLocationPermissionResult

            // Clear pending data.

            pendingUserId = null

            pendingAuthToken = null

            pendingLocationPermissionResult = null

            result?.error(
                "LOCATION_PERMISSION_DENIED",
                "Location permission is required for Guardian AI monitoring.",
                null
            )
        }
    }

    // =========================================================
    // START GUARDIAN CAMERA SERVICE
    // =========================================================

    private fun startGuardianCameraService(
        userId: Int,
        token: String,
        result: MethodChannel.Result
    ) {

        try {

            Log.d(
                TAG,
                "========================================"
            )

            Log.d(
                TAG,
                "STARTING GUARDIAN CAMERA SERVICE"
            )

            Log.d(
                TAG,
                "User ID: $userId"
            )

            Log.d(
                TAG,
                "Location permission confirmed."
            )

            Log.d(
                TAG,
                "========================================"
            )

            // =================================================
            // CREATE SERVICE INTENT
            // =================================================

            val intent =
                Intent(
                    this,
                    GuardianCameraService::class.java
                ).apply {

                    action =
                        GuardianCameraService.ACTION_START

                    // USER ID

                    putExtra(
                        GuardianCameraService.EXTRA_USER_ID,
                        userId
                    )

                    // JWT TOKEN

                    putExtra(
                        GuardianCameraService.EXTRA_AUTH_TOKEN,
                        token
                    )
                }

            Log.d(
                TAG,
                "GuardianCameraService intent created"
            )

            // =================================================
            // START FOREGROUND SERVICE
            // =================================================

            if (
                Build.VERSION.SDK_INT >=
                Build.VERSION_CODES.O
            ) {

                Log.d(
                    TAG,
                    "Starting foreground service..."
                )

                startForegroundService(
                    intent
                )

            } else {

                Log.d(
                    TAG,
                    "Starting normal service..."
                )

                startService(
                    intent
                )
            }

            Log.d(
                TAG,
                "GuardianCameraService start command sent"
            )

            result.success(true)

        } catch (
            e: SecurityException
        ) {

            Log.e(
                TAG,
                "SecurityException while starting camera service",
                e
            )

            result.error(
                "SERVICE_SECURITY_ERROR",
                e.message,
                null
            )

        } catch (
            e: Exception
        ) {

            Log.e(
                TAG,
                "Exception while starting camera service",
                e
            )

            result.error(
                "SERVICE_START_ERROR",
                e.message,
                null
            )
        }
    }
}