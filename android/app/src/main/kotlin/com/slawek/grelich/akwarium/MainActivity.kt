package com.slawek.grelich.akwarium

import android.os.Bundle
import android.util.Log
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        Log.i(STARTUP_TAG, "MainActivity.onCreate BEGIN")
        super.onCreate(savedInstanceState)
        Log.i(STARTUP_TAG, "MainActivity.onCreate END")
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        Log.i(STARTUP_TAG, "configureFlutterEngine BEGIN")
        try {
            super.configureFlutterEngine(flutterEngine)
            Log.i(STARTUP_TAG, "configureFlutterEngine END")
        } catch (error: Throwable) {
            Log.e(STARTUP_TAG, "configureFlutterEngine FAILED", error)
            throw error
        }
    }

    companion object {
        private const val STARTUP_TAG = "AkwarystaStartup"
    }
}
