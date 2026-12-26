# SOC Drill user guide

![The study screen, an alert drill and the progress screen](images/phone.png)

## Install on Android

1. On the phone, open the [releases page](https://github.com/asoraledecnal/soc-drill/releases) and download the APK file.
2. Open the file. Android asks you to allow installs from your browser or file app. Allow it, then tap **Install**.
3. Turn that permission off again after the install.

You need Android 7 or later on a 64-bit ARM phone, which most current phones are.

**This is a test version.** It is signed with a test key. A later version signed with the final key cannot update it. You
would have to remove the test version first, and that deletes its data.

To check the download, compare its SHA-256 value with the one on the releases page: `sha256sum soc-drill-1.0.0-test.1.apk`

## Use the website

Open https://asoraledecnal.github.io/soc-drill/. The website and the Android app keep separate data.

## Study

- **Start 10-item session** mixes drills and quiz questions. Items due for review come first, then new ones.
- **Practice one topic** opens only that topic.

**In an alert drill:**

1. Read the log and **What you know**.
2. Answer the four questions: is it a real threat, how severe it is, which MITRE ATT&CK technique it is, and what to do next.
3. Tap **Check answer**. The app shows the right answers and explains them.

You pass a drill with at most one wrong answer, but the first one (is it a real threat) must be right.

## When items come back

A missed item comes back first in your next session. An item you pass returns after 1, 3, 7, 14, then 30 days. It becomes
**strong** after three correct reviews on different days.

## Progress

The **Progress** tab shows your correct answers, day streak, strong items and each skill, weakest first. **Reset progress**
deletes everything and asks first.

## Your data

Progress stays on your device or in your browser. It is not backed up. You lose it if you remove the app or clear the
browser data.

## Good to know

All alerts are made up. Use them to practice, not as rules for real incidents. Your organization's own procedures come
first.
