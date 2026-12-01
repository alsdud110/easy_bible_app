/// 프리미엄(구독) 기능 전체 스위치.
///
/// 한국 개발자가 Google Play에서 앱 내 결제(구독)를 판매하려면
/// 계정에 사업자등록번호 + 통신판매업 신고번호를 등록해야 합니다.
/// 아직 사업자등록 전이라, 관련 절차가 끝날 때까지 프리미엄 관련 UI
/// (구독 유도 화면, 번역본 잠금, 프리미엄 전면광고 게이팅)를 이 플래그
/// 하나로 꺼둡니다. 광고는 이 플래그와 무관하게 평소대로 계속 노출됩니다.
///
/// 사업자등록 + 통신판매업 신고를 마치고 Play Console에서 구독 상품을
/// 정상적으로 판매할 수 있게 되면, 이 값을 true로 바꾸고 다시 배포하세요.
/// 기존에 만들어둔 구독 코드/UI는 전부 그대로 남아있어서 이 플래그만
/// 바꾸면 다시 동작합니다.
const bool kPremiumFeatureEnabled = false;

/// 스토어 스크린샷 촬영용 빌드(--dart-define=STORE_SHOTS=true)에서는 광고와 추적 허용 팝업을 띄우지 않는다.
/// integration_test/store_shots_test.dart 전용. 평소 빌드에서는 항상 false.
const bool kStoreScreenshotMode = bool.fromEnvironment('STORE_SHOTS');
