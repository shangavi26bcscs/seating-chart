package com.classseat.class_seat

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private val channelName = "com.classseat/storage"
    private val fileName = "classseat_charts.json"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                try {
                    val file = File(filesDir, fileName)
                    when (call.method) {
                        "read" -> {
                            val content = if (file.exists()) file.readText(Charsets.UTF_8) else null
                            result.success(content)
                        }
                        "write" -> {
                            val data = call.argument<String>("data")
                            if (data == null) {
                                result.error("INVALID_ARG", "Missing 'data' string argument.", null)
                            } else {
                                val tempFile = File(filesDir, "$fileName.tmp")
                                tempFile.writeText(data, Charsets.UTF_8)
                                if (file.exists()) {
                                    file.delete()
                                }
                                if (!tempFile.renameTo(file)) {
                                    file.writeText(data, Charsets.UTF_8)
                                    tempFile.delete()
                                }
                                result.success(true)
                            }
                        }
                        else -> result.notImplemented()
                    }
                } catch (e: Exception) {
                    result.error("STORAGE_ERROR", e.message, null)
                }
            }
    }
}
