package com.example.paylock_app

import android.content.Intent
import android.os.Bundle
import com.example.paylock_app.controller.DeviceAdminController
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.paylock.app/device"
    private lateinit var deviceAdminController: DeviceAdminController

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        deviceAdminController = DeviceAdminController(this)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "checkAdminStatus" -> {
                    val status = deviceAdminController.checkAdminStatus()
                    result.success(status)
                }
                "lockDevice" -> {
                    val success = deviceAdminController.lockDevice()
                    result.success(success)
                }
                "unlockDevice" -> {
                    val success = deviceAdminController.unlockDevice()
                    result.success(success)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }
}
