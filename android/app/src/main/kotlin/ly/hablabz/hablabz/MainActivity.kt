package ly.hablabz.hablabz

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Build
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

/** الجزء الخاص بأندرويد: حساس الخطوات وإبقاء الشاشة مضاءة. الطرف الآخر في lib/services/device.dart */
class MainActivity : FlutterActivity() {
    private val permissionCode = 71
    private var pending: MethodChannel.Result? = null

    private val sensors by lazy { getSystemService(Context.SENSOR_SERVICE) as SensorManager }
    private val counter: Sensor? by lazy { sensors.getDefaultSensor(Sensor.TYPE_STEP_COUNTER) }

    // قبل أندرويد 10 لا يحتاج الحساس إلى إذن.
    private fun allowed() = Build.VERSION.SDK_INT < Build.VERSION_CODES.Q ||
        checkSelfPermission(Manifest.permission.ACTIVITY_RECOGNITION) == PackageManager.PERMISSION_GRANTED

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        MethodChannel(messenger, "hablabz/device").setMethodCallHandler { call, result ->
            when (call.method) {
                "stepSensor" -> stepSensor(call.arguments == true, result)
                "keepAwake" -> {
                    val flag = WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
                    if (call.arguments == true) window.addFlags(flag) else window.clearFlags(flag)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        EventChannel(messenger, "hablabz/steps").setStreamHandler(object : EventChannel.StreamHandler {
            private var listener: SensorEventListener? = null

            override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
                val l = object : SensorEventListener {
                    // القيمة هي مجموع الخطوات منذ تشغيل الهاتف.
                    override fun onSensorChanged(event: SensorEvent) = events.success(event.values[0].toInt())
                    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}
                }
                listener = l
                sensors.registerListener(l, counter, SensorManager.SENSOR_DELAY_UI)
            }

            override fun onCancel(arguments: Any?) {
                listener?.let { sensors.unregisterListener(it) }
                listener = null
            }
        })
    }

    private fun stepSensor(ask: Boolean, result: MethodChannel.Result) {
        when {
            counter == null -> result.success("missing")
            allowed() -> result.success("on")
            !ask || pending != null -> result.success("denied")
            else -> {
                pending = result
                requestPermissions(arrayOf(Manifest.permission.ACTIVITY_RECOGNITION), permissionCode)
            }
        }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != permissionCode) return
        pending?.success(if (allowed()) "on" else "denied")
        pending = null
    }
}
