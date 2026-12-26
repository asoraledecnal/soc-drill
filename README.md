# SOC Drill

Practice triaging security alerts and review core cybersecurity topics. One Flutter codebase for Android and the web.

Developed by Lance Edward Dela Rosa.

**Website:** https://asoraledecnal.github.io/soc-drill/  
**Android:** [download the APK](https://github.com/asoraledecnal/soc-drill/releases) (test version)  
**Help:** [user guide](docs/user-guide.md)

![SOC Drill on a phone-sized screen](docs/images/phone.png)

- **20 alert drills:** read the log and context, then choose the verdict, severity, MITRE ATT&CK technique and next step.
- **40 quiz questions:** network security, threats and attacks, cryptography, identity and access, logs and response.
- **Spaced review:** missed items come back first. Right answers return after 1, 3, 7, 14, then 30 days.
- **Private:** progress stays on the device. No account, ads or tracking. Uninstalling or clearing browser data deletes it.

All alerts are made up. Addresses are from documentation or private ranges. Wazuh rule numbers and levels can differ by
version. This is an independent project, not made or endorsed by Wazuh, Inc. or The MITRE Corporation.

## Commands

    flutter test
    flutter run -d chrome
    flutter build web --release --no-web-resources-cdn
    flutter build apk --release --split-per-abi

Save pictures of the main screens: `SHOTS=/tmp/shots flutter test test/app_test.dart`

## Where things are

- `lib/data/`: drills and questions. The first quiz option is the right one; the app shuffles them.
- `lib/store.dart`: progress and review schedule
- `lib/screens/`: study, session and progress screens
- `tool/make_icons.py`: draws the app icon
- `docs/user-guide.md`: how to install and use the app
- `docs/quality.md`: requirements, tests, metrics, risks and release steps

Never change an item `id` after release, because saved progress uses it.

Release builds use `android/key.properties` (not in git) for the upload key. Without it they use the debug key, which
Google Play does not accept.
