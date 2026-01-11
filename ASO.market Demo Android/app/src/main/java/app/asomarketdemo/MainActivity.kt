package app.asomarketdemo

import android.content.Intent
import android.net.Uri
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.tooling.preview.Preview
import app.asomarketdemo.ui.theme.ASOmarketDemoTheme
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import java.net.HttpURLConnection
import java.net.URL
import java.net.URLEncoder

class MainActivity : ComponentActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        setContent {
            ASOmarketDemoTheme {
                Greeting("Android")
            }
        }

        handleIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handleIntent(intent)
    }

    private fun handleIntent(intent: Intent?) {
        val uri: Uri = intent?.data ?: return
        val id = uri.getQueryParameter("id") ?: return
        sendToServer(id)
    }

    private fun sendToServer(id: String) {
        val encoded = URLEncoder.encode(id, "UTF-8")

        val urls = listOf(
            "https://httpbin.org/get?id=$encoded",
            "https://postman-echo.com/get?id=$encoded"
        )

        CoroutineScope(Dispatchers.IO).launch {
            for (url in urls) {
                try {
                    val conn = URL(url).openConnection() as HttpURLConnection
                    conn.connectTimeout = 30_000
                    conn.readTimeout = 30_000

                    if (conn.responseCode in 200..299) {
                        println("Success: $id via $url")
                        return@launch
                    }
                } catch (e: Exception) {
                    e.printStackTrace()
                }
            }
            println("All servers failed")
        }
    }
}

@Composable
fun Greeting(name: String) {
    Text(text = "Hello $name!")
}

@Preview(showBackground = true)
@Composable
fun GreetingPreview() {
    ASOmarketDemoTheme {
        Greeting("Android")
    }
}
