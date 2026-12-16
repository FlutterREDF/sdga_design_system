---
tags: [sdga]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

With the sdga_design_system package, build a "My requests" page for a government services app. The requests load from a fake async repository (wait about 2 seconds), so show a proper loading state first. Above the list there's a Filters button that shows how many filters are active; it opens the filters (a sheet on phones, a panel next to the button on bigger screens) where the user can pick request statuses (Approved, Pending, Rejected) as checkboxes and a request type with radio buttons. Nothing should change until they press Apply, and closing the filters without applying must keep the old filters. The applied filters show as chips next to the button that can be removed one by one. Include main() with light and dark themes.
