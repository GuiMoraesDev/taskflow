# Plan: <Short Title>

## Overview

**Goal:** <the problem that this work solves, and why it is necessary now>

**In scope:** <the paths or subsystems that this plan can change, not themes>

**Out of scope:** <the attractive areas near the work that the plan must not change>. If a task needs one of these areas, stop and tell the owner.

**Constraints:** <each fixed condition, and what it limits>

**Done:** The owner merged each pull request. A test, or an approved reason for no test, covers each criterion. <other conditions that a reader can examine>

## Decisions

This table has the decisions that apply to more than one pull request. The other questions are in the file of their pull request.
Source: owner, kickoff · owner, ahead of time · prior decision (give its location) · agent, reversible

| ID | Decision | Source |
| -- | -------- | ------ |
| D1 | <the decision and its reason, in one line> | owner, kickoff YYYY-MM-DD |

## Pull requests

The rows are in merge order. Independent pull requests run at the same time.

Status: ⬜ not opened · 📝 draft · 👀 ready for review · ✅ merged · ❌ skipped

| Status | PR | Title | Branch | Depends on | Size |
| ------ | -- | ----- | ------ | ---------- | ---- |
| 📝 draft #12 | [PR-1](PR-1.md) | feat: <title> | `feat/<slug>` | none | 140 / 400 code · 210 / 600 total |
| ⬜ not opened | [PR-2](PR-2.md) | fix: <title> | `fix/<slug>` | PR-1 | ~120 / 400 code · ~180 / 600 total |
