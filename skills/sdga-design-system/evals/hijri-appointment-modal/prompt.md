---
tags: [sdga]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

using sdga_design_system, i need a booking page: user taps a button to pick an appointment date from a HIJRI calendar, limited to today through the next 60 days. after picking, show a bottom sheet modal that summarizes the chosen date (formatted in arabic hijri) with confirm and cancel buttons. confirm should return true to the page and show an inline success alert. we store dates in gregorian on the backend so keep a DateTime too.
