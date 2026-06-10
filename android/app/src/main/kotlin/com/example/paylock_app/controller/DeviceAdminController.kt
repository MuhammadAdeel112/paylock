package com.example.paylock_app.controller

import android.app.admin.DevicePolicyManager
import android.content.ComponentName
import android.content.Context
import com.example.paylock_app.PayLockDeviceAdminReceiver

/**
 * Controller handling the business logic for device locking via Device Administration API.
 */
class DeviceAdminController(private val context: Context) {

    private val devicePolicyManager: DevicePolicyManager = 
        context.getSystemService(Context.DEVICE_POLICY_SERVICE) as DevicePolicyManager
    
    private val componentName = ComponentName(context, PayLockDeviceAdminReceiver::class.java)

    /**
     * Checks if the app currently has Device Administrator privileges.
     */
    fun checkAdminStatus(): Boolean {
        return devicePolicyManager.isAdminActive(componentName)
    }

    /**
     * Locks the device screen immediately.
     */
    fun lockDevice(): Boolean {
        if (checkAdminStatus()) {
            try {
                devicePolicyManager.lockNow()
                return true
            } catch (e: Exception) {
                e.printStackTrace()
            }
        }
        return false
    }

    /**
     * Placeholder for unlocking the device.
     * Note: Android does not allow programmatic bypassing of the secure lock screen
     * using standard public APIs.
     */
    fun unlockDevice(): Boolean {
        // Implementation depends on the type of "lock" used. If it's a kiosk mode overlay,
        // unlocking means hiding the overlay. Since we are using lockNow(), unlocking
        // programmatically is restricted.
        return false
    }
}
