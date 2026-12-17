---
tags: [sdga]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

In our Arabic government services app (sdga_design_system), when a payment or a request submission succeeds we show a success screen. The DGA wants us to ask for a satisfaction rating after each transaction: add it so that, right after the success screen appears, the user is asked to rate the service (1 to 5 stars, with an optional comment). Send the rating with our `RatingApi.submit(requestId, stars, comment)` (returns a Future<bool>; fake it with a delay). Thank the user when it's sent, tell them if sending failed, and don't nag them if they say "not now" or close it. The success screen itself already exists, here's its state class header: `class _PaymentSuccessState extends State<PaymentSuccess>` with a `widget.requestId`.
