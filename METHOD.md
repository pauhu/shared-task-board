# Multi-Worker Work: An Open Method

Copyright © 2026 Pauhu Ltd. Written and maintained by Pauhu Ltd. Free to use, copy and adapt under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), with credit to Pauhu Ltd.

A practical method for running several workers on one body of work without them overwriting each other, claiming the same
task twice or checking their own output. It needs no special framework. Plain files, short records and a few rules do the
job.

## The method

Work through the steps in order. Every worker in the system follows the same rules, including the coordinating one.

## 1. Name one owner per task

Every task has one accountable owner, a named person or a named role. An worker may work on a task only when the task
record names it as the holder. Two workers never hold the same task.

Accept when:

- each task id appears once in the task list, with one holder;
- a script fails when a task has two holders or none.

## 2. Write each role down

Write `roles.md`. For each worker role, record its purpose, the inputs it may read, the outputs it may write, the tools it
may use and the tasks it may hold. A role that is not written down is not run.

Accept when:

- every running worker maps to one role in `roles.md`;
- no role lists a write path that another role also writes, unless the file says which one wins.

## 3. Keep shared state in one place

Task states: open, claimed, active, released, done.

All task status lives in one task list file. Every change to a status is a write with a version number. An worker writes
only if the version it read is still the current one. If the version changed, the worker reads again and decides afresh.
This is compare-and-set. The version check and the write must be one atomic operation, such as a database transaction, a
conditional write or a lock. A version check followed by a separate write does not prevent races, because another worker can
write between the two steps. The check stops two workers from silently overwriting each other only when it is atomic.

Accept when:

- a concurrency test with two workers writing the same task, run against the atomic write, produces one accepted write and one refused write;
- the refused write is logged, not dropped.

## 4. Make handoffs records

When one worker passes work to another, it writes a handoff file. The file names the task id, the hash of the input, the
hash of the output, what was checked, what was not checked and the next holder. A handoff with no output hash is
incomplete and is not picked up.

Accept when:

- the receiving worker can rebuild its input from the handoff file and the hashes match;
- an incomplete handoff stays with the sender.

## 5. Lease the work, do not assume it

The holder of a task holds a lease with an expiry time and renews it while working. If the lease expires, the task is
released by its owner or the coordinator, not by the worker that is still running. The next holder resumes from the last
recorded output, not from the start, unless the record says otherwise.

Accept when:

- a task whose lease expired is shown as released in the task list;
- the new holder's first record cites the last good output by hash.

## 6. Keep the reviewer separate

The worker that produced an output is never the worker that approves it. A separate reviewer, which may be a person, reads
the output with the task's acceptance criteria. If the work is code, the review follows the same rules as a coding
worker review.

Accept when:

- the review record names a reviewer different from the producer;
- a script fails any review where the two names match.

## 7. Set stop rules before the run

Write the limits in advance: a maximum number of rounds per task, a maximum number of calls per worker per hour, and the
conditions that send a question to a person. Examples of the last kind: two workers disagree on a fact, a handoff is
refused twice, or a rule in `roles.md` would have to change.

Accept when:

- every limit is a number, written before the run starts;
- the run log shows each stop that fired and what happened next.

## 8. Replay the log

The run log records every claim, write, handoff, release and review, with time and version number. Anyone can replay it
from the start and reach the same final task state. A mismatch between the replay and the live list is a defect to fix
before more work starts.

Accept when:

- the replay script reproduces the final task list exactly;
- a deliberately altered log entry is detected.

## What each check proves and does not prove

- The single-holder check proves no task has two holders in the list. It does not prove the holder is doing the work.
- The compare-and-set test proves a stale write is refused. It does not prove the logic of the write was right.
- The handoff hash check proves the receiver got the stated input. It does not prove the sender's output was correct.
- The lease check proves an abandoned task is released. It does not prove the released work was saved safely outside the
  worker.
- The replay check proves the log matches the list. It does not prove the log recorded every real action, if an worker
  acted outside the log.

## Done means

Done means: each task has one holder, every running role is written down, shared state is changed only through versioned
writes, every handoff is a complete record, reviews were made by someone other than the producer, the stop limits fired
as written when they should, and a replay reproduces the final task list. A system that runs many workers without these
records has not finished the method.

## Files to keep in the repo

    roles.md        one entry per worker role: purpose, reads, writes, tools, tasks
    tasks.tsv       the one task list, with version numbers and holders
    handoffs/       one file per handoff, with input and output hashes
    reviews/        one review record per output, naming producer and reviewer
    limits.md       the stop rules and their numbers, written before the run
    runlog/         the append-only log of claims, writes, handoffs and releases

## Using Pauhu with this method

Pauhu is a modular AI system whose parts fit this method. It does not replace the owners, reviews and limits above. Where
a part supports it, an answer carries a source citation, its version date, the time it was retrieved and a receipt. Those
records help you trace where inputs came from. They do not prove the work right or the run complete.
