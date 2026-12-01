package com.digifaz.izi_test

import android.content.pm.PackageManager
import android.nfc.NfcAdapter
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Point d'entree Android. Expose a Flutter l'etat du lecteur de stickers,
 * lu sans autorisation ni fenetre du systeme : le lecteur n'est jamais
 * ouvert, l'application ne declare aucune autorisation pour lui.
 */
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "stickerReader" -> result.success(stickerReader())
                    else -> result.notImplemented()
                }
            }
    }

    // « ok » : present et active ; « off » : present mais coupe dans les
    // reglages ; « absent » : le telephone n'en a pas ; « unknown » : le
    // systeme n'a pas repondu
    private fun stickerReader(): String = try {
        if (!packageManager.hasSystemFeature(PackageManager.FEATURE_NFC)) {
            "absent"
        } else {
            val adapter = NfcAdapter.getDefaultAdapter(this)
            when {
                adapter == null -> "absent"
                adapter.isEnabled -> "ok"
                else -> "off"
            }
        }
    } catch (error: Exception) {
        "unknown"
    }

    private companion object {
        const val CHANNEL = "izi_test/device"
    }
}
