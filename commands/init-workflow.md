---
description: Create the plan-and-task workflow config for this repo, or reconcile it
argument-hint: ""
allowed-tools: Read, Glob, Grep
---

Follow the `init-workflow` skill from the start to the end. Find the real
scripts and layout of the repo. Ask which model takes each difficulty tier. Ask
if the repo keeps diagrams, and ask for the pull-request conventions. Then write
`.claude/workflow.json` and the CLAUDE.md workflow section.

If `.claude/workflow.json` already exists, this run is a re-run, and step 0 of
the skill controls it. Report the drift against the current file. Ask only
about what changed. Never silently overwrite an answer that is already in the
file.
