package com.example.planty

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel

class MainActivity : FlutterActivity(), EventChannel.StreamHandler, SensorEventListener {
    private val sensors by lazy { getSystemService(Context.SENSOR_SERVICE) as SensorManager }
    private var channel: EventChannel? = null
    private var sink: EventChannel.EventSink? = null
    private var resumed = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = EventChannel(flutterEngine.dartExecutor.binaryMessenger, "planty/ambient_light")
        channel?.setStreamHandler(this)
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        sink = events
        if (resumed) startSensor()
    }

    private fun startSensor() {
        val events = sink ?: return
        val registered = try {
            val sensor = sensors.getDefaultSensor(Sensor.TYPE_LIGHT)
            sensor != null && sensors.registerListener(this, sensor, SensorManager.SENSOR_DELAY_NORMAL)
        } catch (_: RuntimeException) {
            false
        }
        if (!registered) {
            events.success(null)
        }
    }

    override fun onSensorChanged(event: SensorEvent) {
        if (!resumed) return
        val lux = event.values.firstOrNull()
        sink?.success(lux?.takeIf { it.isFinite() && it >= 0 }?.toDouble())
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) = Unit

    override fun onResume() {
        super.onResume()
        resumed = true
        startSensor()
    }

    override fun onPause() {
        resumed = false
        if (sink != null) {
            sensors.unregisterListener(this)
            sink?.success(null)
        }
        super.onPause()
    }

    override fun onCancel(arguments: Any?) {
        sink = null
        sensors.unregisterListener(this)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        onCancel(null)
        channel?.setStreamHandler(null)
        channel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
