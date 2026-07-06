# 모바일 SDK 레시피

> 최종 검증: 2026-07 — SDK API는 Context7로 확인했다. 버전이 올라가 시그니처가 다르면
> 각 라이브러리 공식 문서(아래 표의 패키지명으로 검색)를 우선한다.

`/growth-lab:implement`가 이 문서를 로드해 **사용자 앱 레포에 직접 코드를 심을 때** 쓰는
복붙 가능한 레시피다. 모바일 두 트랙(Android=Google Ads, iOS=Meta)에 제품 분석(Mixpanel
또는 Amplitude)을 얹는 조합을 커버한다. 웹 트랙은 `web-sdk-recipes.md`.

**역할 분담 — 이 문서에서 중복 서술하지 않는 것:**
- activation 이벤트 선택 기준과 "1인 1회" 집계 **원칙**은 `activation-design.md`. 여기서는 그
  원칙을 코드로 구현만 한다.
- 이벤트 네이밍 컨벤션(`_first` 접미사·snake_case)도 `activation-design.md`.
- SDK가 이벤트를 잘 보내는지 **콘솔에서 확인하는 절차**(Firebase DebugView·Meta 테스트 이벤트
  도구)는 `android-google-ads.md` / `ios-meta.md`.
- 시크릿·환경변수 규칙 상세는 `state-schema.md` 6절.
- 스키마 필드명·값(`analytics: mixpanel | amplitude` 등)은 `state-schema.md`가 단일 소스.

---

## 1. 스택 × SDK 매트릭스

전환 추적용 SDK는 **트랙(platform)이 결정**한다 — Android 트랙은 Firebase Analytics
(이벤트를 Google Ads가 전환으로 가져감), iOS 트랙은 Facebook SDK App Events(Meta가 집계).
제품 분석용 SDK는 트랙과 무관하게 `challenge.yaml`의 `analytics` 값(Mixpanel 또는 Amplitude)을 따른다.

| 스택 | 트랙 | 전환 추적 SDK | 제품 분석 SDK | 로컬 플래그 저장소 |
|---|---|---|---|---|
| React Native | Android | `@react-native-firebase/analytics` | `mixpanel-react-native` 또는 `@amplitude/analytics-react-native` | AsyncStorage |
| Flutter | Android | `firebase_analytics` | `mixpanel_flutter` 또는 `amplitude_flutter` | `shared_preferences` |
| Kotlin (네이티브 Android) | Android | `com.google.firebase:firebase-analytics` | `mixpanel-android` 또는 `com.amplitude:analytics-android` | SharedPreferences |
| Swift (네이티브 iOS) | iOS | `FBSDKCoreKit` (App Events) | `Mixpanel-swift` 또는 `AmplitudeSwift` | UserDefaults |

> **RN·Flutter를 iOS 트랙(`platform: ios`)으로 낼 때:** 전환 추적을 Firebase가 아니라 Facebook
> SDK로 바꾼다 — RN은 `react-native-fbsdk-next`, Flutter는 `facebook_app_events`. 초기화·API
> 모양은 아래 Swift 레시피의 FB SDK 부분과 같은 개념이다(App Events `logEvent`). 제품 분석
> SDK(Mixpanel/Amplitude)는 그대로 둔다.

---

## 2. 공통 패턴 (모든 조합 공통)

세 가지 규칙을 모든 스택에서 동일하게 지킨다.

1. **이벤트는 analytics 모듈 한 곳에서만 발송한다.** 화면 곳곳에서 SDK를 직접 부르지 않는다 —
   한 파일(`analytics.*`)에 `trackActivationOnce`·`trackOnboardingStep` 같은 함수를 두고,
   화면은 그 함수만 부른다. 이벤트 이름이 한 곳에 모여야 오타·중복 발송을 막는다.
2. **activation은 로컬 플래그로 1회 가드한다.** 이벤트를 보내기 전에 디바이스 로컬 저장소의
   플래그를 확인하고, 이미 있으면 재발송하지 않는다(`activation-design.md`의 1인 1회 원칙).
3. **유저 프로퍼티 `has_activated`를 함께 세팅한다.** 재설치·기기 변경 상황을 위한 두 번째
   신호로, 제품 분석 SDK의 유저 프로퍼티에 `has_activated: true`를 기록한다.

대표 코드 — React Native + Firebase(Android 트랙) + Mixpanel. 나머지 조합은 3절에서 스택별로 변환:

```ts
// analytics.ts — 이벤트는 이 파일에서만 발송한다
import { getAnalytics, logEvent, setUserProperties } from '@react-native-firebase/analytics';
import { Mixpanel } from 'mixpanel-react-native';
import AsyncStorage from '@react-native-async-storage/async-storage';

const firebase = getAnalytics();
const mixpanel = new Mixpanel(process.env.MIXPANEL_TOKEN!, false); // false = 자동 이벤트 수집 끔
mixpanel.init();

// activation: 한 사용자당 한 번만
export async function trackActivationOnce(event: string) {
  const key = `activated_${event}`;
  if (await AsyncStorage.getItem(key)) return;   // 로컬 가드
  await AsyncStorage.setItem(key, '1');
  await logEvent(firebase, event);               // → Google Ads 전환
  mixpanel.track(event);                         // → 퍼널 분석
  mixpanel.getPeople().set({ has_activated: true });
  await setUserProperties(firebase, { has_activated: 'true' }); // Firebase 유저 프로퍼티는 문자열
}

// 온보딩 단계: 반복 집계해도 되는 퍼널 이벤트
export async function trackOnboardingStep(n: number) {
  const event = `onboarding_step_${n}`;
  await logEvent(firebase, event);
  mixpanel.track(event);
}
```

화면에서는 이렇게만 부른다:

```ts
import { trackActivationOnce, trackOnboardingStep } from './analytics';

trackOnboardingStep(1);                        // 온보딩 1단계 진입
trackActivationOnce('pushup_unlock_first');    // 첫 잠금 해제 성공 순간
```

> **RN Firebase 참고:** v22부터 `analytics().logEvent(...)` 네임스페이스 API는 폐지 예정이라
> 위처럼 **모듈러 API**(`getAnalytics()` + `logEvent(analytics, ...)`)를 쓴다. `google-services.json`
> (Android)만 앱 모듈에 들어가 있으면 Firebase는 별도 init 호출 없이 자동 초기화된다.

---

## 3. 조합별 레시피

각 레시피는 ①설치 ②초기화 ③activation 1회 로깅 ④온보딩 이벤트 순서다. `pushup_unlock_first`는
예시 activation 이벤트이므로 `challenge.yaml`의 `activation.event` 값으로 바꿔 넣는다.

### 3-1. React Native + Firebase + Mixpanel

2절 대표 코드가 이 조합이다. 설치만 별도로:

```bash
yarn add @react-native-firebase/app @react-native-firebase/analytics
yarn add mixpanel-react-native
yarn add @react-native-async-storage/async-storage
cd ios && pod install && cd ..
```

(Android은 `google-services.json`을 `android/app/`에 둔다 — 콘솔 준비는 `android-google-ads.md` 1절.)

### 3-2. React Native + Firebase + Amplitude

```bash
yarn add @react-native-firebase/app @react-native-firebase/analytics
yarn add @amplitude/analytics-react-native
yarn add @react-native-async-storage/async-storage
cd ios && pod install && cd ..
```

```ts
// analytics.ts
import { getAnalytics, logEvent, setUserProperties } from '@react-native-firebase/analytics';
import { init, track, identify, Identify } from '@amplitude/analytics-react-native';
import AsyncStorage from '@react-native-async-storage/async-storage';

const firebase = getAnalytics();
init(process.env.AMPLITUDE_API_KEY!);

export async function trackActivationOnce(event: string) {
  const key = `activated_${event}`;
  if (await AsyncStorage.getItem(key)) return;
  await AsyncStorage.setItem(key, '1');
  await logEvent(firebase, event);                 // → Google Ads 전환
  track(event);                                    // → Amplitude 퍼널
  identify(new Identify().set('has_activated', true));
  await setUserProperties(firebase, { has_activated: 'true' });
}

export async function trackOnboardingStep(n: number) {
  const event = `onboarding_step_${n}`;
  await logEvent(firebase, event);
  track(event);
}
```

### 3-3. Flutter + Firebase + Mixpanel

```yaml
# pubspec.yaml
dependencies:
  firebase_core: ^3.0.0
  firebase_analytics: ^11.0.0
  mixpanel_flutter: ^2.3.0
  shared_preferences: ^2.2.0
```

```dart
// analytics.dart — 이벤트는 이 파일에서만 발송한다
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:mixpanel_flutter/mixpanel_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

final FirebaseAnalytics _firebase = FirebaseAnalytics.instance;
late final Mixpanel _mixpanel;

Future<void> initAnalytics(String mixpanelToken) async {
  _mixpanel = await Mixpanel.init(mixpanelToken, trackAutomaticEvents: false);
}

Future<void> trackActivationOnce(String event) async {
  final prefs = await SharedPreferences.getInstance();
  final key = 'activated_$event';
  if (prefs.getBool(key) == true) return;          // 로컬 가드
  await prefs.setBool(key, true);
  await _firebase.logEvent(name: event);           // → Google Ads 전환
  _mixpanel.track(event);                          // → 퍼널 분석
  _mixpanel.getPeople().set('has_activated', true);
  await _firebase.setUserProperty(name: 'has_activated', value: 'true');
}

Future<void> trackOnboardingStep(int n) async {
  final event = 'onboarding_step_$n';
  await _firebase.logEvent(name: event);
  _mixpanel.track(event);
}
```

(`main()`의 `Firebase.initializeApp()` 뒤에 `await initAnalytics(token)`을 호출한다.)

### 3-4. Flutter + Firebase + Amplitude

```yaml
# pubspec.yaml
dependencies:
  firebase_core: ^3.0.0
  firebase_analytics: ^11.0.0
  amplitude_flutter: ^4.0.0
  shared_preferences: ^2.2.0
```

```dart
// analytics.dart
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:amplitude_flutter/amplitude.dart';
import 'package:amplitude_flutter/configuration.dart';
import 'package:amplitude_flutter/events/base_event.dart';
import 'package:amplitude_flutter/events/identify.dart';
import 'package:shared_preferences/shared_preferences.dart';

final FirebaseAnalytics _firebase = FirebaseAnalytics.instance;
late final Amplitude _amplitude;

Future<void> initAnalytics(String amplitudeApiKey) async {
  _amplitude = Amplitude(Configuration(apiKey: amplitudeApiKey));
  await _amplitude.isBuilt;
}

Future<void> trackActivationOnce(String event) async {
  final prefs = await SharedPreferences.getInstance();
  final key = 'activated_$event';
  if (prefs.getBool(key) == true) return;
  await prefs.setBool(key, true);
  await _firebase.logEvent(name: event);           // → Google Ads 전환
  _amplitude.track(BaseEvent(event));              // → Amplitude 퍼널
  _amplitude.identify(Identify()..set('has_activated', true));
  await _firebase.setUserProperty(name: 'has_activated', value: 'true');
}

Future<void> trackOnboardingStep(int n) async {
  final event = 'onboarding_step_$n';
  await _firebase.logEvent(name: event);
  _amplitude.track(BaseEvent(event));
}
```

### 3-5. Swift (iOS 트랙) + Facebook SDK + Mixpanel

iOS 트랙은 전환 추적을 **Facebook SDK App Events**로 한다. ATT 동의 요청 코드도 포함한다.

설치(Swift Package Manager 권장): Xcode → File → Add Packages 에서
`https://github.com/facebook/facebook-ios-sdk` 와 `https://github.com/mixpanel/mixpanel-swift` 추가.

`Info.plist`에 ATT 안내 문구 키를 넣는다:

```xml
<key>NSUserTrackingUsageDescription</key>
<string>맞춤 광고 측정을 위해 활동을 추적합니다.</string>
```

```swift
// AppDelegate.swift — FB SDK 초기화
import UIKit
import FBSDKCoreKit
import AppTrackingTransparency

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
  func application(_ application: UIApplication,
                   didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
    // App ID·클라이언트 토큰은 콘솔에서 발급받은 값(하드코딩 대신 4절 방식으로 주입)
    Settings.shared.appID = AppConfig.facebookAppID
    Settings.shared.clientToken = AppConfig.facebookClientToken
    ApplicationDelegate.shared.application(application, didFinishLaunchingWithOptions: launchOptions)
    return true
  }
}

// ATT 동의 요청 — 첫 화면이 뜬 뒤 한 번 호출한다
func requestTrackingPermission() {
  ATTrackingManager.requestTrackingAuthorization { _ in }
}
```

```swift
// Analytics.swift — 이벤트는 이 파일에서만 발송한다
import FBSDKCoreKit
import Mixpanel

enum Analytics {
  static func setup() {
    Mixpanel.initialize(token: AppConfig.mixpanelToken, trackAutomaticEvents: false)
  }

  static func trackActivationOnce(_ event: String) {
    let key = "activated_\(event)"
    if UserDefaults.standard.bool(forKey: key) { return }   // 로컬 가드
    UserDefaults.standard.set(true, forKey: key)
    AppEvents.shared.logEvent(AppEvents.Name(event))        // → Meta 전환
    Mixpanel.mainInstance().track(event: event)             // → 퍼널 분석
    Mixpanel.mainInstance().people.set(property: "has_activated", to: true)
  }

  static func trackOnboardingStep(_ n: Int) {
    let event = "onboarding_step_\(n)"
    AppEvents.shared.logEvent(AppEvents.Name(event))
    Mixpanel.mainInstance().track(event: event)
  }
}
```

### 3-6. Swift (iOS 트랙) + Facebook SDK + Amplitude

FB SDK 초기화·ATT 코드는 3-5와 동일하다(`AppDelegate` 그대로). 제품 분석만 Amplitude로 바꾼다.

설치(SPM): `https://github.com/facebook/facebook-ios-sdk` +
`https://github.com/amplitude/Amplitude-Swift`.

```swift
// Analytics.swift
import FBSDKCoreKit
import AmplitudeSwift

enum Analytics {
  static let amplitude = Amplitude(configuration: Configuration(apiKey: AppConfig.amplitudeApiKey))

  static func trackActivationOnce(_ event: String) {
    let key = "activated_\(event)"
    if UserDefaults.standard.bool(forKey: key) { return }
    UserDefaults.standard.set(true, forKey: key)
    AppEvents.shared.logEvent(AppEvents.Name(event))        // → Meta 전환
    amplitude.track(eventType: event)                       // → Amplitude 퍼널
    amplitude.identify(identify: Identify().set(property: "has_activated", value: true))
  }

  static func trackOnboardingStep(_ n: Int) {
    let event = "onboarding_step_\(n)"
    AppEvents.shared.logEvent(AppEvents.Name(event))
    amplitude.track(eventType: event)
  }
}
```

### 3-7. Kotlin (네이티브 Android) + Firebase + Mixpanel

```groovy
// app/build.gradle
dependencies {
    implementation platform('com.google.firebase:firebase-bom:33.1.0')
    implementation 'com.google.firebase:firebase-analytics'
    implementation 'com.mixpanel.android:mixpanel-android:7.5.0'
}
```

(`google-services.json`을 `app/`에 두고 `google-services` 플러그인을 적용한다 — 콘솔 준비는
`android-google-ads.md` 1절.)

```kotlin
// Analytics.kt — 이벤트는 이 객체에서만 발송한다
import android.content.Context
import com.google.firebase.analytics.FirebaseAnalytics
import com.mixpanel.android.mpmetrics.MixpanelAPI
import org.json.JSONObject

object Analytics {
    private lateinit var firebase: FirebaseAnalytics
    private lateinit var mixpanel: MixpanelAPI
    private lateinit var prefs: android.content.SharedPreferences

    fun setup(context: Context, mixpanelToken: String) {
        firebase = FirebaseAnalytics.getInstance(context)
        mixpanel = MixpanelAPI.getInstance(context, mixpanelToken, false)
        prefs = context.getSharedPreferences("growth", Context.MODE_PRIVATE)
    }

    fun trackActivationOnce(event: String) {
        val key = "activated_$event"
        if (prefs.getBoolean(key, false)) return              // 로컬 가드
        prefs.edit().putBoolean(key, true).apply()
        firebase.logEvent(event, null)                        // → Google Ads 전환
        mixpanel.track(event)                                 // → 퍼널 분석
        mixpanel.people.set(JSONObject().put("has_activated", true))
        firebase.setUserProperty("has_activated", "true")
    }

    fun trackOnboardingStep(n: Int) {
        val event = "onboarding_step_$n"
        firebase.logEvent(event, null)
        mixpanel.track(event)
    }
}
```

### 3-8. Kotlin (네이티브 Android) + Firebase + Amplitude

```groovy
// app/build.gradle
dependencies {
    implementation platform('com.google.firebase:firebase-bom:33.1.0')
    implementation 'com.google.firebase:firebase-analytics'
    implementation 'com.amplitude:analytics-android:1.+'
}
```

```kotlin
// Analytics.kt
import android.content.Context
import com.google.firebase.analytics.FirebaseAnalytics
import com.amplitude.android.Amplitude
import com.amplitude.android.Configuration
import com.amplitude.android.events.Identify

object Analytics {
    private lateinit var firebase: FirebaseAnalytics
    private lateinit var amplitude: Amplitude
    private lateinit var prefs: android.content.SharedPreferences

    fun setup(context: Context, amplitudeApiKey: String) {
        firebase = FirebaseAnalytics.getInstance(context)
        amplitude = Amplitude(Configuration(apiKey = amplitudeApiKey, context = context))
        prefs = context.getSharedPreferences("growth", Context.MODE_PRIVATE)
    }

    fun trackActivationOnce(event: String) {
        val key = "activated_$event"
        if (prefs.getBoolean(key, false)) return
        prefs.edit().putBoolean(key, true).apply()
        firebase.logEvent(event, null)                        // → Google Ads 전환
        amplitude.track(event)                                // → Amplitude 퍼널
        amplitude.identify(Identify().set("has_activated", true))
        firebase.setUserProperty("has_activated", "true")
    }

    fun trackOnboardingStep(n: Int) {
        val event = "onboarding_step_$n"
        firebase.logEvent(event, null)
        amplitude.track(event)
    }
}
```

---

## 4. 토큰 주입 규칙

**토큰·API 키를 소스 코드에 하드코딩하지 않는다.** 위 레시피의 `process.env.MIXPANEL_TOKEN`,
`AppConfig.facebookAppID` 같은 참조는 아래처럼 설정/환경에서 주입한 값이다.

- **React Native:** `react-native-config`(`.env` → `Config.MIXPANEL_TOKEN`) 또는 빌드 환경변수.
  `.env`는 `.gitignore`에 넣는다.
- **Flutter:** `--dart-define=MIXPANEL_TOKEN=...`로 빌드 시 주입 →
  `String.fromEnvironment('MIXPANEL_TOKEN')`.
- **Swift:** `.xcconfig` 파일에 키를 두고 `Info.plist`로 노출하거나, 코드에서 읽는 `AppConfig`
  구조체로 감싼다. `.xcconfig`는 커밋하지 않는다.
- **Kotlin:** `local.properties`(git 제외)나 Gradle 프로퍼티 → `BuildConfig` 필드로 노출.

시크릿을 `.growth/` 폴더나 레포에 평문으로 기록하지 않는 규칙, 환경변수 이름 규약은
`state-schema.md` 6절이 단일 소스다.

---

## 5. 동작 확인 — SDK 쪽 디버그 켜기

콘솔에서 **어디를 보는지**는 콘솔 가이드가 담당하고, 여기서는 그 콘솔에 이벤트가 실시간으로
뜨게 하는 **SDK/디바이스 쪽 디버그 스위치**만 켠다.

- **Android 트랙(Firebase DebugView):** 개발 빌드에서 아래 adb 명령으로 디버그 모드를 켜면
  이후 Firebase 콘솔 DebugView에 이벤트가 실시간으로 뜬다.

  ```bash
  adb shell setprop debug.firebase.analytics.app <앱 패키지명>
  # 끄기: adb shell setprop debug.firebase.analytics.app .none.
  ```

  → 그다음 **어디서 보는지**(DebugView 화면·전환 트러블슈팅)는 `android-google-ads.md` 6-1절.

- **iOS 트랙(Facebook SDK):** Meta **테스트 이벤트 도구**는 개발 빌드를 실기기에서 실행하면
  대개 별도 코드 없이 잡힌다. 코드 없는 이벤트까지 흘려보내 확인하려면 `Info.plist`에
  `FacebookCodelessDebugLogEnabled`를 `YES`로 두거나, 코드로
  `Settings.shared.isCodelessDebugLogEnabled = true`를 켠다.
  → **어디서 보는지**(테스트 이벤트 탭)는 `ios-meta.md` 2절.

이벤트가 도착조차 안 하면 광고 문제가 아니라 이 문서(SDK/로깅)의 문제다 — 초기화 호출 위치와
토큰 주입부터 되짚는다.
