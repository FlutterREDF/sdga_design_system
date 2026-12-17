---
tags: [sdga, rtl]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

I need the "تفاصيل الطلب" (request details) screen for our housing support app, built with sdga_design_system. Arabic is the main language, English is also supported. It shows the request status (approved / under review / rejected) and a list of the applicant's details, each as a label with its value: the full name, national ID (1098765432), mobile number (+966 512345678), email (m.alqahtani@example.com), IBAN (SA03 8000 0000 6080 1016 7519), the monthly support amount (2,500.00 riyals) and the total paid so far (30,000 riyals). Last time our team built this, the IBAN and the phone number came out scrambled in Arabic and some values sat on the wrong side of the screen, so please get that right. Amounts must use the new Saudi Riyal symbol. Screen readers should read each label with its value.
