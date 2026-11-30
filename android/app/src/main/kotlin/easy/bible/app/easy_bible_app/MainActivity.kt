package easy.bible.app.easy_bible_app

import android.os.Bundle
import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        // 전체 화면(edge-to-edge) 표시. Android 15(SDK 35)+는 기본 적용되고,
        // 이전 버전도 같은 모양이 되도록 맞춘다. 상태바·내비바 여백은 Flutter(SafeArea)가 처리한다.
        WindowCompat.setDecorFitsSystemWindows(window, false)
        super.onCreate(savedInstanceState)
    }
}
