package com.notjustblocker.app

import android.app.admin.DeviceAdminReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent

class AdminReceiver : DeviceAdminReceiver() {

    // Called when `dpm set-device-owner` succeeds.
    override fun onEnabled(context: Context, intent: Intent) {
        Policy.apply(context)
    }

    companion object {
        fun component(context: Context) = ComponentName(context, AdminReceiver::class.java)
    }
}
