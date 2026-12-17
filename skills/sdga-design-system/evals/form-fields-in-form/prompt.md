---
tags: [sdga, rtl]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

Build the "طلب موعد" (book an appointment) form for our Arabic government app with sdga_design_system. Fields, all required: the appointment date on the Hijri calendar (from today to 60 days ahead, no Fridays), the visit type (one of: حضوري / عن بعد), the services needed (choose at least one of four: تجديد الهوية، إصدار جواز، نقل ملكية، استفسار عام), and the branches the user could go to (a list of 12 cities, pick one or more, should be searchable). The "إرسال الطلب" button stays at the bottom of the screen while the form scrolls. Nothing should show errors until the user taps submit; then every missing field shows its own Arabic error and the screen scrolls to the first one. On success print the values (the date as a Gregorian DateTime) and show a confirmation.
