---
tags: [sdga]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

We need the application flow for our "Shop licence renewal" service, in a Flutter app that uses sdga_design_system. Three steps: applicant details (a mobile number with +966 and a city dropdown, both required), documents (at least one attachment; we upload them ourselves, just show the files and their progress), and a review step where each section can be edited and the user must confirm the information is correct before submitting. After submitting, show a confirmation with the request number. Arabic is the main language and it has to work on phones and tablets. If the user leaves halfway, don't throw their answers away without asking.
