---
name: make-fit-for-human-consumption
description: Use when a draft "reads like it was written by Claude" or "sounds like AI", or when any human-facing prose needs a de-Claude pass.
---

# Make Fit for Human Consumption

## Overview

Working prose optimizes for completeness; human-facing prose optimizes for a reader who wasn't there. This skill is the editing pass that takes a draft and works it over until it reads like a human who cares wrote it.

## When to Use

- The user says a draft "sounds like AI" or "reads like Claude wrote it."
- Any human-facing prose is about to ship: proposal, project description, announcement, summary, Slack post.

## Step 1: The de-Claude pass

Run this checklist over every sentence. These are the observed failure modes, with fixes:

| Tic | Before | After |
| --- | ------ | ----- |
| Intensifiers (real, whole, exactly, fully, genuine) | "processed with the real worker" | "processed by the worker" |
| Restatement tail (punchy fragment repeating the point) | "…and the retry logic fixes that too. The queue is the missing piece." | "…and the retry logic fixes that too." |
| Antithesis half ("X — never Y") | "retries only when a handler is registered — never automatically after a deploy" | "retries only when a handler is registered" |
| Staccato staging | "No new API, no new flag. The job ID is the whole signal." | "The job ID tells the worker everything it needs, so there's no new API." |
| Framing move ("The stakes are bigger than…", "The insight:") | "The insight: the scheduler already knows" | "The scheduler already knows" |
| Cute heading | "Receipts — what the spike surfaced beyond 'it works'" | "Spike findings" |
| Punchy anthropomorphism | "the worker learns one fact" | "the worker gains one field" |
| Em dash introducing a list (should be a colon) | "The worker handles three cases — retries, timeouts, failures." | "The worker handles three cases: retries, timeouts, failures." |
| Em dash forcing two clauses together (needs a connective, or a split if the clauses are truly independent) | "Skipped retries stall the queue — add a handler before deploy." | "Skipped retries stall the queue, so add a handler before deploy." |

Prefer a connective ("so", "since", "while", "which") when the clauses are causally linked, since it states the relationship instead of leaving the reader to infer it. Split into two sentences only when the clauses aren't linked and forcing them together would read as staccato.

## Step 2: Vocabulary discipline

- **One meaning per loaded term.** If a verb names a specific domain action (e.g. "retry" = the specific backoff job), never apply it to anything else: producers "enqueue," consumers "dequeue," clients "poll."
- **Don't verb the domain's nouns.** "A worker queues jobs" collides with queue-the-noun in scheduler prose. Use "adds jobs to," "enqueues."
- **No session shorthand.** Phrases coined while working ("wires the field", "probe", "the red") mean nothing to a reader who didn't ride along. Describe the action ("passes the job ID from the producer into the worker") or define the term at first use.
- **Name the acting system** even when inferable: "The scheduler picks a job's priority…" not "the priority is chosen…".
- **Scope words precisely.** "The first payload that arrives" is ambiguous. Say what "first" is counting: "the job's first-arriving payload."

## Common Mistakes

| Mistake | Fix |
| ------- | --- |
| Compressing by shortening sentences instead of cutting content | Select harder; write what remains in full sentences |
| Skipping the user's read | The author's ear is the test suite, so expect and invite correction passes |
