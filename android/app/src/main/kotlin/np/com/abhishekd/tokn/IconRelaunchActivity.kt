package np.com.abhishekd.tokn

import android.app.Activity
import android.content.Intent
import android.os.Bundle

/** Gives the reopened app a task that is independent of any launcher alias. */
class IconRelaunchActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        startActivity(Intent(this, MainActivity::class.java))
        finish()
    }
}
