---
tags: [sdga]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

Our "طلباتي" (my requests) screen only handles the happy path. Using sdga_design_system, rebuild it so every state is designed: while the requests load from the API, when the user has no requests yet, when loading fails (no internet, server error), and when they search the list and nothing matches. Each request shows a title, a reference number, a date and a status. Use a fake repository with a delay and a way to make it return no data or throw, so I can see every state. The app is Arabic.
