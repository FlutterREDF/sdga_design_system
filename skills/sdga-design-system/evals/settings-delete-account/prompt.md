---
tags: [sdga]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

Make a Settings screen with the SDGA design system. It needs an app bar titled Settings, a side drawer with Home/Profile/Settings items, switch tiles for 'Push notifications' and 'Dark mode' (dark mode should actually switch the app theme), a tag that shows the account status 'Verified', and a red destructive 'Delete account' button at the bottom. That button opens a confirmation dialog that returns a bool, and if it's confirmed, show a notification toast. Include main() and the app setup with light and dark themes.
