package com.notjustblocker.app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class ApplyReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) = Policy.apply(context)
}

class UpdateReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) = Policy.apply(context)
}
