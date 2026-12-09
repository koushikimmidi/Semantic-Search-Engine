---
title: Semantic Intent Search Engine
emoji: 🔎
colorFrom: green
colorTo: gray
sdk: docker
app_port: 7860
pinned: true
license: mit
short_description: AI support agent that answers from your documents
---

# Semantic Intent Search Engine — live demo

An AI support agent that answers questions from an organisation's own documents, cites its
sources, and replies automatically only when it is confident — everything else goes to a person
with a drafted answer.

**Try it:** on the sign-in page click **Explore the demo**. You enter the employee workspace with
a sample education knowledge base (course policies, FAQs and technical-support guides).

- **Ask** — try *"How many days do I have to ask for a refund?"* and open the numbered citations.
- **Test a message** — see whether an email would be answered automatically or sent to review.
- **Review queue** and **Overview** — the human side of the workflow and its analytics.

Notes about this demo:

- It runs on a free CPU Space with a compact language model (`qwen2.5:1.5b`), so an answer takes
  roughly 10–30 seconds. The full project runs larger models (e.g. Gemma) on your own hardware.
- Email automation is disabled; nothing is ever emailed.
- Data resets whenever the Space restarts. After a period without visitors the Space sleeps and
  takes a minute or two to wake up.

**Source code, documentation and installation guide:**
<https://github.com/koushikimmidi/Semantic-Search-Engine>

Built by Koushik Immidi · MIT License
