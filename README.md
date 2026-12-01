# Pauhu Shared Task Board

Shared task board method: run several AI workers on shared work with coordinated claims, reviews and receipts. Free developer key via GitHub.

This repository is a base pack: the open method in [METHOD.md](METHOD.md), plus everything an AI coding assistant needs to connect to the Pauhu demo backend over MCP. Fork it and build your own expansion pack.

## Quickstart

1. Get a free Pauhu developer key by signing in with GitHub at https://api.pauhu.dev/v1/dev/github/start (terms: https://pauhu.dev/developer-terms/). Free, 90 days, 50 requests a day (reset 00:00 UTC), at most 5 a minute.
2. Set it in your own environment: `export PAUHU_DEV_KEY=...`
3. Run one example: `bash examples/quickstart.sh`, `node examples/quickstart.mjs` or `python3 examples/quickstart.py`. Without a key, each stops and says where to get one.
4. To connect an AI assistant, use `examples/mcp-config.json` or `server.json`. Instructions for AI assistants are in [AGENTS.md](AGENTS.md).

## The Method

[METHOD.md](METHOD.md) is a step-by-step method you can run with your own tools, with checkable acceptance criteria and what each check does and does not prove.

## Utensils

Empty templates and checks for the files the method names. Each check prints PASS, FAIL or SKIP and exits 1 only on FAIL. SKIP means the record has no entries yet, so nothing was verified; on an empty template a PASS means there was no record to fail, not that the work was done. A check proves record format and links, not that the method is complete, and it never runs a test or reads a served copy.

- `roles.md`: one entry per worker role with purpose, reads, writes, tools and tasks held (`roles.md` section headings are placeholders).
- `tasks.tsv`: the one task list, with version numbers and holders (header only).
- `handoffs/`: one file per handoff with input and output hashes (`handoffs/TEMPLATE.md`).
- `reviews/`: one review per output naming producer and reviewer (`reviews/TEMPLATE.md`).
- `limits.md`: stop rules as whole numbers, written before the run.
- `runlog/log.tsv`: the append-only log of claims, writes, handoffs, releases and reviews (header only).
- `checks/check-roles.sh`: fails a role with a blank purpose, read, write or tool field.
- `checks/check-tasks.sh`: fails a task listed twice, with no holder, a bad version or status, a claimed or active task whose `lease_expires` is not a real UTC time or is already in the past, or a runlog row with a bad time, version, event or unknown task. Header only: SKIP. State transitions are not replayed: the check sees only the current status.
- `checks/check-handoffs.sh`: fails a handoff with a blank field or a hash that is not hex.
- `checks/check-reviews.sh`: fails a review with no SHIP or REVISE verdict, or where the reviewer is the producer.
- `checks/check-limits.sh`: fails a stop limit that is not a whole number, or sets limits with no question route.
- `checks/check-runlog.sh`: fails a log line with a bad time, unknown event, bad version or no task id.
- `checks/check-replay.sh`: fails when the log replays to a different final version from `tasks.tsv`.
- `.github/workflows/checks.yml`: runs every script in `checks/` on push.

## The Pauhu Menu

This repository is one item on [the Pauhu Menu](https://github.com/pauhu), which lists every Pauhu repository and the developer key terms in one place.

## Build Your Own Expansion Pack

Fork this base pack and add your own tools; see [EXTENDING.md](EXTENDING.md). Keep the LICENSE and NOTICE files.

## Licence

METHOD.md is licensed under CC BY 4.0, with credit to Pauhu Ltd. Every other file in this repository, including code, configuration, README.md, AGENTS.md and llms.txt, is licensed under the Apache License 2.0 ([LICENSE](LICENSE), [NOTICE](NOTICE)).

Copyright © 2026 Pauhu Ltd. Written and maintained by Pauhu Ltd.
