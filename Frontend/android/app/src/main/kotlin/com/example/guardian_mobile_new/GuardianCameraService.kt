package com.example.guardian_mobile_new

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.ImageFormat
import android.hardware.camera2.CameraCaptureSession
import android.hardware.camera2.CameraCharacteristics
import android.hardware.camera2.CameraDevice
import android.hardware.camera2.CameraManager
import android.hardware.camera2.CaptureFailure
import android.hardware.camera2.CaptureRequest
import android.media.ImageReader
import android.os.Build
import android.os.Handler
import android.os.HandlerThread
import android.os.IBinder
import android.util.Log

import androidx.core.content.ContextCompat

import com.google.android.gms.location.FusedLocationProviderClient
import com.google.android.gms.location.LocationServices
import com.google.android.gms.location.Priority
import com.google.android.gms.tasks.CancellationTokenSource

import org.json.JSONObject

import java.io.DataOutputStream
import java.io.File
import java.io.FileInputStream
import java.net.HttpURLConnection
import java.net.URL
import java.net.URLEncoder
import java.util.UUID
import java.util.concurrent.Executors


class GuardianCameraService : Service() {

    companion object {

        private const val TAG = "GuardianCameraService"

        private const val CHANNEL_ID = "guardian_camera_service"
        private const val NOTIFICATION_ID = 999

        const val ACTION_START =
            "com.example.guardian_mobile_new.START_CAMERA"

        const val ACTION_STOP =
            "com.example.guardian_mobile_new.STOP_CAMERA"

        const val EXTRA_USER_ID = "user_id"
        const val EXTRA_AUTH_TOKEN = "auth_token"

        private const val BASE_URL =
            "http://192.168.1.8:8000"

        private const val RECOGNIZE_ENDPOINT =
            "/face/recognize"

        private const val INTRUDER_ALERT_ENDPOINT =
            "/intruders/alert"

        private const val IMAGE_WIDTH = 1280
        private const val IMAGE_HEIGHT = 720

        private const val FIRST_CAPTURE_DELAY = 1000L
        private const val MONITORING_INTERVAL = 5000L

        private const val CONNECT_TIMEOUT = 30000
        private const val READ_TIMEOUT = 120000
    }


    // =========================================================
    // CAMERA
    // =========================================================

    private lateinit var cameraManager: CameraManager

    private var cameraDevice: CameraDevice? = null

    private var captureSession: CameraCaptureSession? = null

    private var imageReader: ImageReader? = null

    private var cameraThread: HandlerThread? = null

    private var cameraHandler: Handler? = null

    private var cameraId: String? = null


    // =========================================================
    // LOCATION
    // =========================================================

    private lateinit var fusedLocationClient:
            FusedLocationProviderClient


    // =========================================================
    // USER
    // =========================================================

    private var userId: Int = -1


    // =========================================================
    // AUTH TOKEN
    // =========================================================

    private var authToken: String? = null


    // =========================================================
    // NETWORK
    // =========================================================

    private val networkExecutor =
        Executors.newSingleThreadExecutor()


    // =========================================================
    // STATE
    // =========================================================

    @Volatile
    private var monitoringActive = false

    @Volatile
    private var captureInProgress = false

    @Volatile
    private var serviceStopping = false


    // =========================================================
    // SERVICE CREATE
    // =========================================================

    override fun onCreate() {
        super.onCreate()

        Log.d(TAG, "========================================")
        Log.d(TAG, "GUARDIAN CAMERA SERVICE CREATED")
        Log.d(TAG, "========================================")

        createNotificationChannel()

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(
                NOTIFICATION_ID,
                createNotification()
            )
        } else {
            startForeground(
                NOTIFICATION_ID,
                createNotification()
            )
        }

        cameraManager =
            getSystemService(Context.CAMERA_SERVICE)
                    as CameraManager

        fusedLocationClient =
            LocationServices.getFusedLocationProviderClient(
                this
            )

        startCameraThread()
    }


    // =========================================================
    // START COMMAND
    // =========================================================

    override fun onStartCommand(
        intent: Intent?,
        flags: Int,
        startId: Int
    ): Int {

        if (intent == null) {
            Log.w(TAG, "Received null intent.")
            return START_NOT_STICKY
        }

        Log.d(TAG, "========================================")
        Log.d(TAG, "GUARDIAN CAMERA SERVICE COMMAND")
        Log.d(TAG, "Action: ${intent.action}")
        Log.d(TAG, "========================================")


        // -----------------------------------------------------
        // USER ID
        // -----------------------------------------------------

        val receivedUserId =
            intent.getIntExtra(
                EXTRA_USER_ID,
                -1
            )

        if (receivedUserId != -1) {
            userId = receivedUserId

            Log.d(
                TAG,
                "User ID received: $userId"
            )
        }


        // -----------------------------------------------------
        // AUTH TOKEN
        // -----------------------------------------------------

        val receivedToken =
            intent.getStringExtra(
                EXTRA_AUTH_TOKEN
            )

        if (!receivedToken.isNullOrBlank()) {

            authToken = receivedToken

            Log.d(
                TAG,
                "Authentication token received."
            )
        }


        // -----------------------------------------------------
        // ACTION
        // -----------------------------------------------------

        when (intent.action) {

            ACTION_START -> {

                serviceStopping = false
                monitoringActive = true

                Log.d(
                    TAG,
                    "START NATIVE CAMERA REQUEST"
                )

                if (userId == -1) {

                    Log.e(
                        TAG,
                        "Cannot start monitoring: User ID missing."
                    )

                    monitoringActive = false

                    return START_NOT_STICKY
                }

                if (authToken.isNullOrBlank()) {

                    Log.e(
                        TAG,
                        "Cannot start monitoring: Auth token missing."
                    )

                    monitoringActive = false

                    return START_NOT_STICKY
                }

                Log.d(TAG, "User ID: $userId")
                Log.d(TAG, "Authentication token available.")

                openFrontCamera()
            }


            ACTION_STOP -> {

                Log.d(
                    TAG,
                    "STOP NATIVE CAMERA REQUEST"
                )

                serviceStopping = true
                monitoringActive = false

                stopCamera()

                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                    stopForeground(
                        STOP_FOREGROUND_REMOVE
                    )
                } else {
                    @Suppress("DEPRECATION")
                    stopForeground(true)
                }

                stopSelfResult(startId)
            }


            else -> {

                Log.w(
                    TAG,
                    "Unknown service action: ${intent.action}"
                )
            }
        }

        return START_NOT_STICKY
    }


    // =========================================================
    // CAMERA THREAD
    // =========================================================

    private fun startCameraThread() {

        if (cameraThread != null) {
            return
        }

        cameraThread =
            HandlerThread(
                "GuardianCameraThread"
            )

        cameraThread?.start()

        cameraHandler =
            Handler(
                cameraThread!!.looper
            )

        Log.d(
            TAG,
            "Camera background thread started."
        )
    }


    // =========================================================
    // FIND FRONT CAMERA
    // =========================================================

    private fun findFrontCamera(): String? {

        return try {

            for (
                id in cameraManager.cameraIdList
            ) {

                val characteristics =
                    cameraManager.getCameraCharacteristics(
                        id
                    )

                val facing =
                    characteristics.get(
                        CameraCharacteristics.LENS_FACING
                    )

                if (
                    facing ==
                    CameraCharacteristics.LENS_FACING_FRONT
                ) {

                    Log.d(
                        TAG,
                        "Front camera found: $id"
                    )

                    return id
                }
            }

            null

        } catch (e: Exception) {

            Log.e(
                TAG,
                "Unable to find front camera.",
                e
            )

            null
        }
    }


    // =========================================================
    // OPEN FRONT CAMERA
    // =========================================================

    private fun openFrontCamera() {

        if (!monitoringActive) {
            return
        }

        val cameraPermission =
            ContextCompat.checkSelfPermission(
                this,
                Manifest.permission.CAMERA
            )

        if (
            cameraPermission !=
            PackageManager.PERMISSION_GRANTED
        ) {

            Log.e(
                TAG,
                "Camera permission NOT granted."
            )

            monitoringActive = false

            return
        }

        cameraId = findFrontCamera()

        if (cameraId == null) {

            Log.e(
                TAG,
                "Front camera NOT found."
            )

            monitoringActive = false

            return
        }

        if (cameraDevice != null) {

            Log.d(
                TAG,
                "Camera already open."
            )

            return
        }

        try {

            Log.d(
                TAG,
                "Opening front camera: $cameraId"
            )

            cameraManager.openCamera(
                cameraId!!,
                cameraStateCallback,
                cameraHandler
            )

        } catch (e: SecurityException) {

            Log.e(
                TAG,
                "Camera security error.",
                e
            )

            monitoringActive = false

        } catch (e: Exception) {

            Log.e(
                TAG,
                "Camera open error.",
                e
            )

            monitoringActive = false
        }
    }


    // =========================================================
    // CAMERA STATE CALLBACK
    // =========================================================

    private val cameraStateCallback =
        object : CameraDevice.StateCallback() {

            override fun onOpened(
                camera: CameraDevice
            ) {

                Log.d(
                    TAG,
                    "========================================"
                )

                Log.d(
                    TAG,
                    "NATIVE CAMERA OPENED"
                )

                Log.d(
                    TAG,
                    "========================================"
                )

                if (!monitoringActive) {

                    camera.close()

                    return
                }

                cameraDevice = camera

                createImageReader()

                createCaptureSession()
            }


            override fun onDisconnected(
                camera: CameraDevice
            ) {

                Log.e(
                    TAG,
                    "Camera disconnected."
                )

                camera.close()

                cameraDevice = null
            }


            override fun onError(
                camera: CameraDevice,
                error: Int
            ) {

                Log.e(
                    TAG,
                    "Camera error: $error"
                )

                camera.close()

                cameraDevice = null

                if (monitoringActive) {

                    Log.e(
                        TAG,
                        "Camera error while monitoring."
                    )
                }
            }
        }


    // =========================================================
    // IMAGE READER
    // =========================================================

    private fun createImageReader() {

        try {

            imageReader?.close()

            imageReader =
                ImageReader.newInstance(
                    IMAGE_WIDTH,
                    IMAGE_HEIGHT,
                    ImageFormat.JPEG,
                    2
                )

            imageReader?.setOnImageAvailableListener(
                { reader ->

                    processCameraImage(
                        reader
                    )
                },
                cameraHandler
            )

            Log.d(
                TAG,
                "ImageReader initialized."
            )

        } catch (e: Exception) {

            Log.e(
                TAG,
                "ImageReader creation error.",
                e
            )
        }
    }


    // =========================================================
    // PROCESS CAMERA IMAGE
    // =========================================================

    private fun processCameraImage(
        reader: ImageReader
    ) {

        var image: android.media.Image? = null

        try {

            image =
                reader.acquireLatestImage()

            if (image == null) {
                return
            }

            val buffer =
                image.planes[0].buffer

            val bytes =
                ByteArray(
                    buffer.remaining()
                )

            buffer.get(bytes)

            Log.d(
                TAG,
                "========================================"
            )

            Log.d(
                TAG,
                "NATIVE CAMERA IMAGE CAPTURED"
            )

            Log.d(
                TAG,
                "User ID: $userId"
            )

            Log.d(
                TAG,
                "Image bytes: ${bytes.size}"
            )

            Log.d(
                TAG,
                "========================================"
            )

            saveCapturedImage(bytes)

        } catch (e: Exception) {

            captureInProgress = false

            Log.e(
                TAG,
                "Image processing error.",
                e
            )

        } finally {

            image?.close()
        }
    }


    // =========================================================
    // CREATE CAPTURE SESSION
    // =========================================================

    private fun createCaptureSession() {

        val camera =
            cameraDevice ?: return

        val reader =
            imageReader ?: return

        try {

            camera.createCaptureSession(
                listOf(reader.surface),

                object :
                    CameraCaptureSession.StateCallback() {

                    override fun onConfigured(
                        session: CameraCaptureSession
                    ) {

                        if (!monitoringActive) {

                            session.close()

                            return
                        }

                        Log.d(
                            TAG,
                            "========================================"
                        )

                        Log.d(
                            TAG,
                            "NATIVE CAMERA CAPTURE SESSION READY"
                        )

                        Log.d(
                            TAG,
                            "========================================"
                        )

                        captureSession = session

                        scheduleNextCapture(
                            FIRST_CAPTURE_DELAY
                        )
                    }


                    override fun onConfigureFailed(
                        session: CameraCaptureSession
                    ) {

                        Log.e(
                            TAG,
                            "Camera capture session FAILED."
                        )

                        session.close()
                    }
                },

                cameraHandler
            )

        } catch (e: Exception) {

            Log.e(
                TAG,
                "Capture session error.",
                e
            )
        }
    }


    // =========================================================
    // SCHEDULE NEXT CAPTURE
    // =========================================================

    private fun scheduleNextCapture(
        delay: Long
    ) {

        if (!monitoringActive) {
            return
        }

        cameraHandler?.postDelayed(
            {

                if (!monitoringActive) {
                    return@postDelayed
                }

                captureImage()

            },
            delay
        )
    }


    // =========================================================
    // CAPTURE IMAGE
    // =========================================================

    private fun captureImage() {

        if (!monitoringActive) {
            return
        }

        if (captureInProgress) {

            Log.d(
                TAG,
                "Previous capture still processing."
            )

            scheduleNextCapture(
                MONITORING_INTERVAL
            )

            return
        }

        val camera =
            cameraDevice ?: return

        val session =
            captureSession ?: return

        val reader =
            imageReader ?: return

        captureInProgress = true

        try {

            val request =
                camera.createCaptureRequest(
                    CameraDevice.TEMPLATE_STILL_CAPTURE
                )

            request.addTarget(
                reader.surface
            )

            request.set(
                CaptureRequest.CONTROL_AF_MODE,
                CaptureRequest.CONTROL_AF_MODE_CONTINUOUS_PICTURE
            )

            session.capture(
                request.build(),

                object :
                    CameraCaptureSession.CaptureCallback() {

                    override fun onCaptureCompleted(
                        session: CameraCaptureSession,
                        request: CaptureRequest,
                        result:
                        android.hardware.camera2.TotalCaptureResult
                    ) {

                        Log.d(
                            TAG,
                            "Capture completed successfully."
                        )
                    }


                    override fun onCaptureFailed(
                        session: CameraCaptureSession,
                        request: CaptureRequest,
                        failure: CaptureFailure
                    ) {

                        captureInProgress = false

                        Log.e(
                            TAG,
                            "Camera capture failed. " +
                                "Reason: ${failure.reason}"
                        )

                        scheduleNextCapture(
                            MONITORING_INTERVAL
                        )
                    }
                },

                cameraHandler
            )

        } catch (e: Exception) {

            captureInProgress = false

            Log.e(
                TAG,
                "Image capture error.",
                e
            )

            scheduleNextCapture(
                MONITORING_INTERVAL
            )
        }
    }


    // =========================================================
    // SAVE CAPTURED IMAGE
    // =========================================================

    private fun saveCapturedImage(
        bytes: ByteArray
    ) {

        try {

            val folder =
                File(
                    cacheDir,
                    "guardian_monitoring"
                )

            if (!folder.exists()) {
                folder.mkdirs()
            }

            val file =
                File(
                    folder,
                    "monitoring_${System.currentTimeMillis()}.jpg"
                )

            file.outputStream().use { output ->
                output.write(bytes)
            }

            Log.d(
                TAG,
                "========================================"
            )

            Log.d(
                TAG,
                "MONITORING IMAGE SAVED"
            )

            Log.d(
                TAG,
                "User ID: $userId"
            )

            Log.d(
                TAG,
                "Image: ${file.absolutePath}"
            )

            Log.d(
                TAG,
                "========================================"
            )

            uploadImageToBackend(file)

        } catch (e: Exception) {

            captureInProgress = false

            Log.e(
                TAG,
                "Image save error.",
                e
            )

            scheduleNextCapture(
                MONITORING_INTERVAL
            )
        }
    }


    // =========================================================
    // GET CURRENT LOCATION
    // =========================================================

    private fun getCurrentLocation(
        onLocationReceived:
            (
                latitude: Double?,
                longitude: Double?
            ) -> Unit
    ) {

        try {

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

            if (!fineGranted && !coarseGranted) {

                Log.e(
                    TAG,
                    "LOCATION PERMISSION NOT GRANTED"
                )

                onLocationReceived(
                    null,
                    null
                )

                return
            }

            val cancellationTokenSource =
                CancellationTokenSource()

            fusedLocationClient
                .getCurrentLocation(
                    Priority.PRIORITY_HIGH_ACCURACY,
                    cancellationTokenSource.token
                )
                .addOnSuccessListener { location ->

                    if (location != null) {

                        Log.d(
                            TAG,
                            "LOCATION RECEIVED"
                        )

                        Log.d(
                            TAG,
                            "Latitude: ${location.latitude}"
                        )

                        Log.d(
                            TAG,
                            "Longitude: ${location.longitude}"
                        )

                        onLocationReceived(
                            location.latitude,
                            location.longitude
                        )

                    } else {

                        Log.e(
                            TAG,
                            "CURRENT LOCATION IS NULL"
                        )

                        onLocationReceived(
                            null,
                            null
                        )
                    }
                }
                .addOnFailureListener { exception ->

                    Log.e(
                        TAG,
                        "LOCATION ERROR",
                        exception
                    )

                    onLocationReceived(
                        null,
                        null
                    )
                }

        } catch (e: Exception) {

            Log.e(
                TAG,
                "LOCATION EXCEPTION",
                e
            )

            onLocationReceived(
                null,
                null
            )
        }
    }


    // =========================================================
    // UPLOAD IMAGE TO FASTAPI
    // =========================================================

    private fun uploadImageToBackend(
        file: File
    ) {

        val currentUserId = userId
        val token = authToken

        if (currentUserId == -1) {

            Log.e(
                TAG,
                "Cannot upload image: User ID missing."
            )

            captureInProgress = false

            scheduleNextCapture(
                MONITORING_INTERVAL
            )

            return
        }

        if (token.isNullOrBlank()) {

            Log.e(
                TAG,
                "Cannot upload image: Authentication token missing."
            )

            captureInProgress = false

            scheduleNextCapture(
                MONITORING_INTERVAL
            )

            return
        }

        networkExecutor.execute {

            var connection:
                    HttpURLConnection? = null

            try {

                Log.d(
                    TAG,
                    "========================================"
                )

                Log.d(
                    TAG,
                    "SENDING IMAGE TO FASTAPI"
                )

                Log.d(
                    TAG,
                    "User ID: $currentUserId"
                )

                Log.d(
                    TAG,
                    "File: ${file.absolutePath}"
                )

                Log.d(
                    TAG,
                    "========================================"
                )

                val endpoint =
                    "$BASE_URL$RECOGNIZE_ENDPOINT/$currentUserId"

                val url =
                    URL(endpoint)

                connection =
                    url.openConnection()
                            as HttpURLConnection

                connection.requestMethod = "POST"
                connection.connectTimeout =
                    CONNECT_TIMEOUT
                connection.readTimeout =
                    READ_TIMEOUT

                connection.doInput = true
                connection.doOutput = true
                connection.useCaches = false

                connection.setRequestProperty(
                    "Authorization",
                    "Bearer $token"
                )

                val boundary =
                    "----GuardianAI${UUID.randomUUID()}"

                connection.setRequestProperty(
                    "Content-Type",
                    "multipart/form-data; boundary=$boundary"
                )

                DataOutputStream(
                    connection.outputStream
                ).use { output ->

                    output.writeBytes(
                        "--$boundary\r\n"
                    )

                    output.writeBytes(
                        "Content-Disposition: form-data; " +
                            "name=\"image\"; " +
                            "filename=\"monitoring.jpg\"\r\n"
                    )

                    output.writeBytes(
                        "Content-Type: image/jpeg\r\n"
                    )

                    output.writeBytes("\r\n")

                    FileInputStream(file).use { input ->

                        val buffer =
                            ByteArray(8192)

                        while (true) {

                            val bytesRead =
                                input.read(buffer)

                            if (bytesRead == -1) {
                                break
                            }

                            output.write(
                                buffer,
                                0,
                                bytesRead
                            )
                        }
                    }

                    output.writeBytes("\r\n")

                    output.writeBytes(
                        "--$boundary--\r\n"
                    )

                    output.flush()
                }

                val responseCode =
                    connection.responseCode

                val responseStream =
                    if (
                        responseCode in 200..299
                    ) {
                        connection.inputStream
                    } else {
                        connection.errorStream
                    }

                val response =
                    responseStream
                        ?.bufferedReader()
                        ?.use { it.readText() }
                        ?: ""

                Log.d(
                    TAG,
                    "========================================"
                )

                Log.d(
                    TAG,
                    "FASTAPI RECOGNITION RESPONSE"
                )

                Log.d(
                    TAG,
                    "STATUS: $responseCode"
                )

                Log.d(
                    TAG,
                    "DATA: $response"
                )

                Log.d(
                    TAG,
                    "========================================"
                )

                if (
                    responseCode in 200..299
                ) {

                    processRecognitionResponse(
                        response
                    )

                } else {

                    Log.e(
                        TAG,
                        "FastAPI returned HTTP $responseCode"
                    )

                    Log.e(
                        TAG,
                        "Backend response: $response"
                    )
                }

            } catch (e: Exception) {

                Log.e(
                    TAG,
                    "========================================"
                )

                Log.e(
                    TAG,
                    "FASTAPI UPLOAD ERROR"
                )

                Log.e(
                    TAG,
                    "Error: ${e.message}",
                    e
                )

                Log.e(
                    TAG,
                    "========================================"
                )

            } finally {

                connection?.disconnect()

                captureInProgress = false

                try {

                    if (file.exists()) {

                        file.delete()

                        Log.d(
                            TAG,
                            "Temporary monitoring image deleted."
                        )
                    }

                } catch (e: Exception) {

                    Log.w(
                        TAG,
                        "Unable to delete temporary image.",
                        e
                    )
                }

                cameraHandler?.post {

                    if (
                        monitoringActive &&
                        !serviceStopping
                    ) {

                        scheduleNextCapture(
                            MONITORING_INTERVAL
                        )
                    }
                }
            }
        }
    }


    // =========================================================
    // PROCESS RECOGNITION RESPONSE
    // =========================================================

    private fun processRecognitionResponse(
        response: String
    ) {

        try {

            val json =
                JSONObject(response)

            val recognized =
                json.optBoolean(
                    "recognized",
                    false
                )

            val message =
                json.optString(
                    "message",
                    ""
                )

            val intruderSaved =
                json.optBoolean(
                    "intruder_saved",
                    false
                )

            val intruderPath =
                json.optString(
                    "intruder_path",
                    ""
                )

            Log.d(
                TAG,
                "Recognition response:"
            )

            Log.d(
                TAG,
                "recognized = $recognized"
            )

            Log.d(
                TAG,
                "message = $message"
            )

            Log.d(
                TAG,
                "intruder_saved = $intruderSaved"
            )

            Log.d(
                TAG,
                "intruder_path = $intruderPath"
            )


            // -------------------------------------------------
            // OWNER
            // -------------------------------------------------

            if (recognized) {

                Log.d(
                    TAG,
                    "OWNER DETECTED"
                )

                Log.d(
                    TAG,
                    "No intruder action required."
                )

                return
            }


            // -------------------------------------------------
            // NO FACE
            // -------------------------------------------------

            if (
                message.equals(
                    "Face not detected",
                    ignoreCase = true
                )
            ) {

                Log.d(
                    TAG,
                    "NO FACE DETECTED"
                )

                return
            }


            // -------------------------------------------------
            // UNKNOWN PERSON
            // -------------------------------------------------

            if (
                message.equals(
                    "Unknown Person",
                    ignoreCase = true
                ) ||
                message.equals(
                    "Unknown person",
                    ignoreCase = true
                )
            ) {

                handleUnknownPerson(
                    message,
                    intruderSaved,
                    intruderPath
                )

                return
            }


            // -------------------------------------------------
            // FALLBACK
            // -------------------------------------------------

            val lowerMessage =
                message.lowercase()

            if (
                lowerMessage.contains("unknown") ||
                lowerMessage.contains("intruder")
            ) {

                handleUnknownPerson(
                    message,
                    intruderSaved,
                    intruderPath
                )

            } else {

                Log.w(
                    TAG,
                    "No intruder action taken."
                )
            }

        } catch (e: Exception) {

            Log.e(
                TAG,
                "Failed to parse recognition JSON.",
                e
            )

            Log.e(
                TAG,
                "Raw response: $response"
            )
        }
    }


    // =========================================================
    // UNKNOWN PERSON
    // =========================================================

    private fun handleUnknownPerson(
        message: String,
        intruderSaved: Boolean,
        intruderPath: String
    ) {

        Log.e(
            TAG,
            "========================================"
        )

        Log.e(
            TAG,
            "UNKNOWN PERSON DETECTED"
        )

        Log.e(
            TAG,
            "User ID: $userId"
        )

        Log.e(
            TAG,
            "Message: $message"
        )

        Log.e(
            TAG,
            "Intruder saved: $intruderSaved"
        )

        Log.e(
            TAG,
            "Intruder path: $intruderPath"
        )

        Log.e(
            TAG,
            "========================================"
        )

        getCurrentLocation { latitude, longitude ->

            if (
                latitude != null &&
                longitude != null
            ) {

                val mapsUrl =
                    "https://www.google.com/maps/search/" +
                        "?api=1&query=$latitude,$longitude"

                Log.e(
                    TAG,
                    "========================================"
                )

                Log.e(
                    TAG,
                    "INTRUDER LOCATION"
                )

                Log.e(
                    TAG,
                    "User ID: $userId"
                )

                Log.e(
                    TAG,
                    "Latitude: $latitude"
                )

                Log.e(
                    TAG,
                    "Longitude: $longitude"
                )

                Log.e(
                    TAG,
                    "Maps URL: $mapsUrl"
                )

                Log.e(
                    TAG,
                    "========================================"
                )

                sendIntruderAlertData(
                    latitude,
                    longitude,
                    mapsUrl,
                    intruderPath
                )

            } else {

                Log.e(
                    TAG,
                    "INTRUDER LOCATION NOT AVAILABLE"
                )
            }
        }
    }


    // =========================================================
    // SEND INTRUDER ALERT
    // =========================================================

    private fun sendIntruderAlertData(
        latitude: Double,
        longitude: Double,
        mapsUrl: String,
        intruderPath: String
    ) {

        val currentUserId =
            userId

        val token =
            authToken

        if (currentUserId == -1) {

            Log.e(
                TAG,
                "Cannot send intruder alert: User ID missing."
            )

            return
        }

        networkExecutor.execute {

            var connection:
                    HttpURLConnection? = null

            try {

                val encodedMapsUrl =
                    URLEncoder.encode(
                        mapsUrl,
                        "UTF-8"
                    )

                val encodedIntruderPath =
                    URLEncoder.encode(
                        intruderPath,
                        "UTF-8"
                    )

                val alertUrl =
                    "$BASE_URL" +
                        "$INTRUDER_ALERT_ENDPOINT" +
                        "/$currentUserId" +
                        "?latitude=$latitude" +
                        "&longitude=$longitude" +
                        "&maps_url=$encodedMapsUrl" +
                        "&intruder_path=$encodedIntruderPath"

                Log.e(
                    TAG,
                    "========================================"
                )

                Log.e(
                    TAG,
                    "SENDING INTRUDER ALERT TO FASTAPI"
                )

                Log.e(
                    TAG,
                    "User ID: $currentUserId"
                )

                Log.e(
                    TAG,
                    "Latitude: $latitude"
                )

                Log.e(
                    TAG,
                    "Longitude: $longitude"
                )

                Log.e(
                    TAG,
                    "Image: $intruderPath"
                )

                Log.e(
                    TAG,
                    "========================================"
                )

                val url =
                    URL(alertUrl)

                connection =
                    url.openConnection()
                            as HttpURLConnection

                connection.requestMethod = "POST"

                connection.connectTimeout =
                    CONNECT_TIMEOUT

                connection.readTimeout =
                    READ_TIMEOUT

                connection.doInput = true
                connection.doOutput = false
                connection.useCaches = false

                if (!token.isNullOrBlank()) {

                    connection.setRequestProperty(
                        "Authorization",
                        "Bearer $token"
                    )
                }

                connection.connect()

                val responseCode =
                    connection.responseCode

                val responseStream =
                    if (
                        responseCode in 200..299
                    ) {
                        connection.inputStream
                    } else {
                        connection.errorStream
                    }

                val response =
                    responseStream
                        ?.bufferedReader()
                        ?.use { it.readText() }
                        ?: ""

                Log.e(
                    TAG,
                    "========================================"
                )

                Log.e(
                    TAG,
                    "INTRUDER ALERT RESPONSE"
                )

                Log.e(
                    TAG,
                    "HTTP STATUS: $responseCode"
                )

                Log.e(
                    TAG,
                    "RESPONSE: $response"
                )

                Log.e(
                    TAG,
                    "========================================"
                )

                if (
                    responseCode in 200..299
                ) {

                    Log.e(
                        TAG,
                        "INTRUDER ALERT SENT SUCCESSFULLY"
                    )

                } else {

                    Log.e(
                        TAG,
                        "INTRUDER ALERT FAILED"
                    )
                }

            } catch (e: Exception) {

                Log.e(
                    TAG,
                    "========================================"
                )

                Log.e(
                    TAG,
                    "INTRUDER ALERT NETWORK ERROR"
                )

                Log.e(
                    TAG,
                    "Error Type: ${e.javaClass.simpleName}"
                )

                Log.e(
                    TAG,
                    "Error: ${e.message}",
                    e
                )

                Log.e(
                    TAG,
                    "========================================"

                )

            } finally {

                connection?.disconnect()
            }
        }
    }


    // =========================================================
    // STOP CAMERA
    // =========================================================

    private fun stopCamera() {

        try {

            Log.d(
                TAG,
                "========================================"
            )

            Log.d(
                TAG,
                "STOPPING NATIVE CAMERA"
            )

            Log.d(
                TAG,
                "========================================"
            )

            monitoringActive = false

            cameraHandler?.removeCallbacksAndMessages(
                null
            )

            try {
                captureSession?.stopRepeating()
            } catch (_: Exception) {
            }

            try {
                captureSession?.abortCaptures()
            } catch (_: Exception) {
            }

            captureSession?.close()
            captureSession = null

            cameraDevice?.close()
            cameraDevice = null

            imageReader?.close()
            imageReader = null

            captureInProgress = false

            Log.d(
                TAG,
                "Native camera stopped."
            )

        } catch (e: Exception) {

            Log.e(
                TAG,
                "Camera stop error.",
                e
            )
        }
    }


    // =========================================================
    // SERVICE DESTROY
    // =========================================================

    override fun onDestroy() {

        Log.d(
            TAG,
            "========================================"
        )

        Log.d(
            TAG,
            "GUARDIAN CAMERA SERVICE DESTROYED"
        )

        Log.d(
            TAG,
            "========================================"
        )

        serviceStopping = true
        monitoringActive = false

        stopCamera()

        try {

            networkExecutor.shutdownNow()

        } catch (e: Exception) {

            Log.e(
                TAG,
                "Network executor shutdown error.",
                e
            )
        }

        try {

            cameraThread?.quitSafely()

        } catch (e: Exception) {

            Log.e(
                TAG,
                "Camera thread shutdown error.",
                e
            )
        }

        cameraThread = null
        cameraHandler = null

        Log.d(
            TAG,
            "Guardian Camera Service completely stopped."
        )

        super.onDestroy()
    }


    // =========================================================
    // BIND
    // =========================================================

    override fun onBind(
        intent: Intent?
    ): IBinder? {

        return null
    }


    // =========================================================
    // NOTIFICATION CHANNEL
    // =========================================================

    private fun createNotificationChannel() {

        if (
            Build.VERSION.SDK_INT >=
            Build.VERSION_CODES.O
        ) {

            val channel =
                NotificationChannel(
                    CHANNEL_ID,
                    "Guardian AI Camera Monitoring",
                    NotificationManager.IMPORTANCE_LOW
                )

            channel.description =
                "Guardian AI background camera monitoring"

            channel.setShowBadge(false)

            val manager =
                getSystemService(
                    NotificationManager::class.java
                )

            manager.createNotificationChannel(
                channel
            )
        }
    }


    // =========================================================
    // NOTIFICATION
    // =========================================================

    private fun createNotification(): Notification {

        return if (
            Build.VERSION.SDK_INT >=
            Build.VERSION_CODES.O
        ) {

            Notification.Builder(
                this,
                CHANNEL_ID
            )
                .setContentTitle(
                    "Guardian AI"
                )
                .setContentText(
                    "Background monitoring is active"
                )
                .setSmallIcon(
                    android.R.drawable.ic_menu_camera
                )
                .setOngoing(true)
                .setCategory(
                    Notification.CATEGORY_SERVICE
                )
                .build()

        } else {

            @Suppress("DEPRECATION")
            Notification.Builder(this)
                .setContentTitle(
                    "Guardian AI"
                )
                .setContentText(
                    "Background monitoring is active"
                )
                .setSmallIcon(
                    android.R.drawable.ic_menu_camera
                )
                .setOngoing(true)
                .build()
        }
    }
}