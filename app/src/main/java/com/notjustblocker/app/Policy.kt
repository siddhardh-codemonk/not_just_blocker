package com.notjustblocker.app

import android.app.admin.DevicePolicyManager
import android.content.Context
import android.os.Bundle
import android.util.Log

object Policy {
    private const val TAG = "not_just_blocker"

    // Chromium-based browsers. A package that ignores the key, or isn't installed,
    // is harmless: the restriction just sits there unused. The OS keeps it,
    // so it still applies if the browser is installed later.
    private val INCOGNITO_OFF = listOf(
        "com.android.chrome",
        "com.chrome.beta",
        "com.chrome.dev",
        "com.chrome.canary",
        "com.brave.browser",
        "com.brave.browser_beta",
        "com.brave.browser_nightly",
        "com.microsoft.emmx",
    )

    // Fallback: browsers that ignore the policy get greyed out entirely.
    // Put "com.brave.browser" here if brave://policy doesn't show the key.
    private val SUSPEND = listOf<String>()

    fun apply(context: Context) {
        val dpm = context.getSystemService(DevicePolicyManager::class.java)
        if (!dpm.isDeviceOwnerApp(context.packageName)) {
            Log.w(TAG, "Not device owner yet, nothing applied")
            return
        }
        val admin = AdminReceiver.component(context)

        // 1 = Incognito / private tabs disabled
        val restrictions = Bundle().apply { putInt("IncognitoModeAvailability", 1) }
        INCOGNITO_OFF.forEach { dpm.setApplicationRestrictions(admin, it, restrictions) }

        if (SUSPEND.isNotEmpty()) {
            val failed = dpm.setPackagesSuspended(admin, SUSPEND.toTypedArray(), true)
            if (failed.isNotEmpty()) Log.w(TAG, "Could not suspend: ${failed.joinToString()}")
        }

        Log.i(TAG, "Policy applied to ${INCOGNITO_OFF.size} browsers, suspended ${SUSPEND.size}")
    }
}
