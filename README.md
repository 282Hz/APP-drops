# DROPS

수업 발표용 전해질·수분 주입 시뮬레이션. 땀 측정을 누르면 선택한 철수·유리·맹구의 개별 가상 센서 프로필이 활성화된다. 달리기 시작 후 1초마다 운동 시간 1분이 흐른다. 공급을 켜면 운동 10분 동안의 손실을 한 묶음으로 병에 주입한다. 운동을 일시 정지해도 이미 쌓인 10분분을 공급할 수 있다.

운동 중 땀에서 잃은 수분은 땀 분비율에 시간을 곱해 추정한다. 나트륨·칼륨·염화물량은 손실 부피에 이온 농도와 몰질량을 곱한다. 물병은 빈 상태(0 L)로 시작하며, 자동 주입량이 물병에 누적된다. 1 M NaCl·KCl 가상 저장액의 부피도 총 주입량에 포함된다. 염화물 농도가 두 양이온 농도의 합인 것은 시연용 중성 염 모델의 단순화다. 10분 주기와 세 사람의 구체적인 수치는 시연 설정이다. 혈중 검사 참고치는 앱의 정보 창에 별도로 표시한다.

- [Baker, 2017 · Sweating Rate and Sweat Sodium Concentration in Athletes](https://pubmed.ncbi.nlm.nih.gov/28332116/)
- [Baker, 2019 · Physiology of sweat gland function](https://pubmed.ncbi.nlm.nih.gov/31608304/)
- [MedlinePlus · Blood sodium](https://medlineplus.gov/ency/article/003481.htm), [potassium](https://medlineplus.gov/ency/article/003484.htm), [chloride](https://medlineplus.gov/ency/article/003485.htm)

## Web

`flutter pub get` 후 `flutter build web --release`로 `build/web`을 생성한다. GitHub Actions에서는 **DROPS-Web** 아티팩트로 받을 수 있다.

## Android

GitHub Actions의 **DROPS Android APK** 실행에서 arm64 Android 설치 파일을 받을 수 있다. 수업 시연용 디버그 서명으로 패키징한다. 로컬의 경우 Flutter 3.38.5와 Android SDK, Java 17, Git Bash 또는 Bash를 설치한 후 다음을 실행한다.

```sh
bash android/bootstrap-gradle.sh
flutter pub get
flutter test
flutter build apk --release --split-per-abi
```

시작 화면은 282Hz 로고의 화살표를 순서대로 그리고, DROPS 이름과 입 끝의 반짝임을 보여준 뒤 메인 화면으로 전환한다.
