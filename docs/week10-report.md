# 10주차 Frontend 리포트 — 앱 완성도 점검과 릴리스

## 미션 완료 정보

| 항목 | 내용 |
| --- | --- |
| 이름 / 닉네임 | 이석태 / 태이 |
| 저장소 | https://github.com/seoktae-lee/movielog |
| 브랜치 | `feature/week-10` (`feature/week-9`에서 분기) |
| Pull Request | https://github.com/seoktae-lee/movielog/pull/12 |
| 검증 | `flutter analyze` 0 · 테스트 239개 통과 · release APK를 Android 17(API 37) 에뮬레이터에 설치해 Smoke Test 12단계 성공 |

## 구현한 것

| 영역 | 내용 | 주요 파일 |
| --- | --- | --- |
| A. 앱 아이콘 | MovieLog SVG 로고로 1024×1024 원본(`assets/icon/app_icon.png`)을 만들고 `flutter_launcher_icons`로 Android mipmap·iOS AppIcon 생성 | `pubspec.yaml` |
| A. 네이티브 Splash | `flutter_native_splash`, 배경 `#FAF9F5`(AppColors.warmWhite) + 앱 아이콘. Android 12+는 `android_12` 섹션 따로 | `pubspec.yaml`, `res/values*/styles.xml` |
| A. 앱 정보 | 표시명 `MovieLog`(Android label·iOS CFBundleDisplayName), `version: 1.0.0+1`, `applicationId`/Bundle ID `com.makeus.movielog.app` | `build.gradle.kts`, `Info.plist`, `project.pbxproj` |
| A. 패키지 이름 | `namespace`·`MainActivity.kt`의 package 선언·폴더를 `com.makeus.movielog`로 함께 옮김. `com.example` 없음 | `android/app/src/main/kotlin/com/makeus/movielog/` |
| A. INTERNET | main `AndroidManifest.xml`에 직접 선언 (기본 프로젝트는 debug/profile Manifest에만 있음) | `AndroidManifest.xml` |
| B. 환경값 | `.env`는 `.gitignore`에 있고 Git 이력에 없음, `pubspec.yaml` assets에 등록 → release에서도 TMDB 조회 성공 | `.gitignore`, `pubspec.yaml` |
| C. 앱 정보 화면 | 마이페이지 ⓘ → `/my/about`(root Navigator, 가운데 제목 "앱 정보" + 뒤로가기). `package_info_plus` 버전, TMDB 공식 로고(MovieLog 로고보다 작게), 고지 문구. 글자는 `AppTextStyles` | `app_info_service.dart`, `about_view_model.dart`, `about_screen.dart` |
| D. 서명 | upload keystore(`$HOME/movielog-upload.jks`, 프로젝트 밖) + `android/key.properties`(gitignore). release `signingConfig`를 debug → release로 | `build.gradle.kts`, `.gitignore` |
| Challenge B | 어댑티브 아이콘: 전경(`app_icon_foreground.png`, 로고를 가운데 약 66% 안에) + 배경 단색 `#FAF9F5` | `pubspec.yaml` |

## 빌드와 서명 확인

```
flutter clean && flutter pub get && flutter analyze && flutter test
flutter build apk --release
✓ Built build/app/outputs/flutter-apk/app-release.apk (58.5MB)
```

`apksigner verify --verbose --print-certs`:

- Verifies, v2 scheme true
- APK 인증서 DN: `CN=MovieLog, O=UMC`
- APK 인증서 SHA-256: `61:0D:43:A3:…:28:E5:38:E3`
- `keytool -list -v`로 본 upload keystore SHA-256: `61:0D:43:A3:…:28:E5:38:E3` → **일치** (인증서 이름이 아니라 지문으로 비교)

## 릴리스 Smoke Test (release APK, Pixel 9 에뮬레이터 Android 17 / API 37)

| # | 단계 | 결과 | 증거 |
| --- | --- | --- | --- |
| 1 | 앱 시작(홈 화면 아이콘 탭) | 성공 | w10-01 |
| 2 | 네이티브 Splash → 8주차 세션 Splash 구분 | 성공 | w10-02(OS가 그림: 로고만) → w10-16(Flutter `/start`: 문구 포함) |
| 3 | 로그인 화면 진입(토큰 없음) | 성공 | w10-03 |
| 4 | 회원가입 → 로그인 성공 | 성공 | w10-04, w10-05 |
| 5 | 홈 인기 영화 표시 | 성공 | w10-05 |
| 6 | 영화 목록 / 검색(`inception`) | 성공 | w10-06, w10-07 |
| 7 | 영화 상세 진입 | 성공 | w10-08 |
| 8 | 즐겨찾기 등록 → 해제 | 성공 | w10-09, w10-12 |
| 9 | 마이페이지 → 내 즐겨찾기(등록 후 1편, 해제 후 빈 화면) | 성공 | w10-10, w10-11, w10-13 |
| 10 | 앱 정보 화면에서 버전 `1.0.0 (1)`·TMDB 출처 | 성공 | w10-14 |
| 11 | 앱 재실행 시 세션 복원 → 로그아웃 | 성공 | w10-15, w10-17 |
| 12 | 로그아웃 뒤 재실행해도 로그인 화면(보호 화면 차단) | 성공 | w10-18 |
| - | AAB 빌드 / Play 내부 테스트 | 미검증 | Play Console 계정 없음 |
| - | iOS 배포용 IPA | 미검증 | 유료 Apple Developer Program 없음 |

- 실습용 테스트 계정(`@example.com`)을 release 앱의 회원가입으로 새로 만들어 사용했다. 비밀번호는 캡처에 보이지 않게(가림 처리된 입력칸) 했다.
- 캡처에 토큰·JWT·keystore 경로·개인 이메일이 없다.

## 트러블슈팅

**1. release 빌드가 `sdkmanager ... exit value 126`으로 실패**

- 문제 상황: `flutter build apk --release`가 Gradle 설정 단계에서 실패. debug 빌드는 됐다.
- 오류 메시지: `sdkmanager: line 111: .../cmdline-tools/latest/bin/android: Bad CPU type in executable`
- 원인: release는 네이티브 라이브러리 처리를 위해 NDK(`flutter.ndkVersion` = 28.2.13676358)가 필요하다. Gradle이 NDK를 자동 설치하려고 sdkmanager를 불렀는데, 최신 cmdline-tools의 sdkmanager는 Intel(x86_64) 바이너리 `android`를 호출하고, Rosetta가 없는 Apple Silicon Mac에서는 실행되지 않는다.
- 수정: 구글 공식 NDK r28c(`Pkg.Revision = 28.2.13676358` 확인)를 받아 `~/Library/Android/sdk/ndk/28.2.13676358`에 직접 넣었다.
- 결과: 다시 빌드 → `app-release.apk` 생성 성공.

**2. `flutter_launcher_icons`가 0.9.3으로 설치됨**

- 문제 상황: `flutter pub add --dev flutter_launcher_icons`가 워크북(^0.14.4)보다 훨씬 오래된 버전을 골랐다.
- 원인: 버전 제약 없이 추가하면 pub이 다른 패키지와 충돌하지 않는 버전을 고르는데, 이때 함께 추가한 `flutter_native_splash`와 의존성(image 등) 조합 때문에 낮은 버전이 선택됐다.
- 수정: `flutter pub add --dev 'flutter_launcher_icons:^0.14.4' 'flutter_native_splash:^2.4.6'`로 버전을 명시.

**3. 패키지 이름 변경 시 MainActivity 위치**

- `namespace`만 바꾸면 `ClassNotFoundException: ...MainActivity`가 날 수 있어서, `git mv`로 `kotlin/com/example/movielog/MainActivity.kt` → `kotlin/com/makeus/movielog/`로 옮기고 package 선언도 같이 바꿨다. `grep -rn com.example android ios`로 남은 곳이 없는지 확인.

## Challenge Mission

- **B. 어댑티브 아이콘**: 적용. 홈 화면 아이콘(w10-01)에서 원형 마스크 안에 로고가 잘리지 않는다.
- **A. iOS 릴리스 빌드(계정 없이 가능한 범위)**: Xcode 27.2. `flutter build ios --release --no-codesign` → `✓ Built build/ios/iphoneos/Runner.app (20.3MB)`. 빌드된 앱 Info.plist: Bundle ID `com.makeus.movielog.app`, 표시명 `MovieLog`, 버전 `1.0.0`(빌드 1). 무서명이라 기기 설치는 불가. 시뮬레이터 실행 화면은 미검증(이번에는 Android Smoke Test에 집중).

## 학습 회고

(본인 말로 학습 후 채울 것)
