---
tags: [sdga, dates]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

Our QA team keeps filing bugs that dates in our Arabic app (sdga_design_system) mix digit styles: one place says ١٧ ديسمبر and another 26 جمادى الآخرة. A teammate wanted to add a global helper that replaces every digit in the app. Build an "موعدي" (my appointment) screen that shows the appointment date in Gregorian and its Hijri equivalent side by side, with a button that opens a Hijri calendar to change the date (from today up to the end of next Hijri month). The UI is Arabic only. All the dates on this screen, including inside the picker, must use the same digits. Also tell me whether we really need that global helper, and what to do if the business later asks for Arabic-Indic digits everywhere.
