package com.dimsseung.suar

import android.annotation.SuppressLint
import android.content.Context
import android.os.Handler
import android.os.Looper
import android.webkit.*
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject
import java.io.ByteArrayInputStream

/** One invisible document. No JavaScript interface, host paths or file URLs. */
class TerminalBridge(private val context: Context, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "suar/terminal")
    private val timer = Handler(Looper.getMainLooper())
    private val origin = "https://suar.invalid/"
    private val files = setOf("index.html", "bridge.js", "shell.js", "vm.js", "libv86.js",
        "v86.wasm", "bios.bin", "vga.bin", "linux.bin", "initrd.bin")
    private var web: WebView? = null
    private var pending: MethodChannel.Result? = null
    private var vm = false

    init {
        channel.setMethodCallHandler { call, reply ->
            when (call.method) {
                "stop" -> {
                    stop("cancelled")
                    reply.success(null)
                }
                "run", "vm" -> {
                    val data = call.arguments as? String
                    if (pending != null || data == null || data.length > 1500000) {
                        reply.error("busy", "Permintaan ditolak.", null)
                    } else {
                        val linux = call.method == "vm"
                        if (linux != vm) stop("switch")
                        vm = linux
                        pending = reply
                        val deadline = if (vm) {
                            if (web == null) 240000L else 60000L
                        } else if (web == null) 15000L else 6500L
                        timer.postDelayed({ if (pending === reply) stop("timeout") }, deadline)
                        try {
                            val ready = { send(reply, data) }
                            if (web == null) create(ready) else ready()
                        } catch (_: Exception) { stop("unavailable") }
                    }
                }
                else -> reply.notImplemented()
            }
        }
    }

    @SuppressLint("SetJavaScriptEnabled")
    private fun create(ready: () -> Unit) {
        val page = WebView(context)
        web = page
        page.settings.apply {
            allowFileAccess = false
            allowContentAccess = false
            blockNetworkLoads = true
            javaScriptEnabled = true
            cacheMode = WebSettings.LOAD_NO_CACHE
        }
        page.webViewClient = object : WebViewClient() {
            override fun shouldOverrideUrlLoading(view: WebView, request: WebResourceRequest) = true
            override fun shouldInterceptRequest(view: WebView, request: WebResourceRequest): WebResourceResponse {
                val url = request.url.toString()
                val name = url.removePrefix(origin)
                if (url == origin + name && name in files && request.method == "GET") {
                    val mime = when (name.substringAfterLast('.')) {
                        "html" -> "text/html"
                        "js" -> "application/javascript"
                        "wasm" -> "application/wasm"
                        else -> "application/octet-stream"
                    }
                    try {
                        // v86 uses a fixed nested timer worker to yield between CPU slices.
                        val workers = if (name == "vm.js") "blob:" else "'self'"
                        val headers = mapOf("Content-Security-Policy" to
                            "default-src 'none'; script-src 'self' 'wasm-unsafe-eval'; worker-src $workers; connect-src 'self'")
                        return WebResourceResponse(mime, null, 200, "OK", headers, context.assets.open("terminal/$name"))
                    } catch (_: java.io.IOException) { }
                }
                return WebResourceResponse("text/plain", "utf-8", 403, "Denied", emptyMap(), ByteArrayInputStream(byteArrayOf()))
            }
            override fun onPageFinished(view: WebView, url: String) {
                if (view === web && url == origin + "index.html") ready()
            }
            override fun onRenderProcessGone(view: WebView, detail: RenderProcessGoneDetail): Boolean {
                if (view === web) stop("renderer")
                return true
            }
        }
        page.loadUrl(origin + "index.html")
    }

    private fun send(reply: MethodChannel.Result, data: String) {
        if (pending !== reply) return
        web?.evaluateJavascript("start($vm," + JSONObject.quote(data) + ")") { poll(reply) }
    }

    private fun poll(reply: MethodChannel.Result) {
        if (pending !== reply) return
        web?.evaluateJavascript("window.answer") { json ->
            if (pending !== reply) return@evaluateJavascript
            if (json == null || json == "null") {
                timer.postDelayed({ poll(reply) }, if (vm) 70L else 24L)
            } else if (json.length > 1500000 || !json.startsWith("{")) {
                stop("limit")
            } else {
                timer.removeCallbacksAndMessages(null)
                pending = null
                reply.success(json)
            }
        }
    }

    private fun stop(reason: String) {
        timer.removeCallbacksAndMessages(null)
        val page = web
        web = null
        page?.destroy()
        pending?.error(reason, "Runtime dihentikan.", null)
        pending = null
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        stop("closed")
    }
}
