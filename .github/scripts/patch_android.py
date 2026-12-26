"""AndroidManifest.xml ga INTERNET ruxsati va ustatop://login-callback havolasini qo'shadi."""
import pathlib
import re

manifest = pathlib.Path("android/app/src/main/AndroidManifest.xml")
s = manifest.read_text(encoding="utf-8")

if "android.permission.INTERNET" not in s:
    s = s.replace(
        "<application",
        '<uses-permission android:name="android.permission.INTERNET"/>\n    <application',
        1,
    )

intent = """<intent-filter>
                <action android:name="android.intent.action.VIEW"/>
                <category android:name="android.intent.category.DEFAULT"/>
                <category android:name="android.intent.category.BROWSABLE"/>
                <data android:scheme="ustatop" android:host="login-callback"/>
            </intent-filter>"""

if "login-callback" not in s:
    s, n = re.subn(
        r'(<activity[^>]*android:name="\.MainActivity"[^>]*>)',
        lambda m: m.group(1) + "\n            " + intent,
        s,
        count=1,
    )
    assert n == 1, "MainActivity topilmadi"

manifest.write_text(s, encoding="utf-8")
print("AndroidManifest.xml yangilandi")
