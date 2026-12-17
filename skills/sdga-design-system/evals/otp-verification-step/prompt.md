---
tags: [sdga, rtl]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

After the user signs in with their national ID and password in our Arabic government app (sdga_design_system), we send a 6-digit code by SMS. Build the verification screen: "أدخل رمز التحقق المرسل إلى جوالك المنتهي بـ 0123", the code input (it should fill itself from the SMS on iOS and Android), a countdown before they can resend the code (60 seconds), a "تحقق" button and a "استخدام حساب آخر" option. Some of our users have the Arabic keyboard set to Arabic-Indic digits, so ٤٥٦٧٨٩ has to work as well as 456789. A wrong code shows an error. When the code is right go to the home screen (just use a placeholder HomePage). It must not overflow when the keyboard is open, and it should look right on tablets too.
