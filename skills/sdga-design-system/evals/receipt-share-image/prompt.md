---
tags: [sdga, rtl]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

In our Arabic/English government payments app (sdga_design_system), after a successful payment the user can tap "مشاركة الإيصال" to share the receipt as an image on WhatsApp etc. The receipt shows our logo (an asset PNG) and the ministry emblem (an SVG via flutter_svg), the service name, the payment reference number, the date, the amount paid (1,250.00 riyals, with the Saudi Riyal symbol) and a "تم الدفع" status. The image should be generated in the background without showing the receipt on screen first, look exactly like our SDGA design, and be correct in Arabic. Our first attempt gave blank logos and a crash about SDGAColorScheme, so please explain what's needed. Use share_plus to share the PNG.
