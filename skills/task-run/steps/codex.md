Read when: a tier in `models` maps to a non-Claude model.

## Step 3 - red

A tier mapped to a Codex model - any value that is not a Claude alias, such as
`gpt-6-luna` - runs through Codex instead of a Claude model: spawn
`codex:codex-rescue` with `--model <value>` leading its prompt and the same brief
after it. That needs the Codex plugin installed and logged in; without it, stop
(`stop:codex`) and say so rather than falling back to a Claude model.

## Step 6 - the gates

When `models.mechanical` is a Codex model, no Claude agent can run on it. Spawn
`codex:codex-rescue` with `--model <value>` instead, and paste the gate-runner's
procedure and report format into its prompt along with the instruction to edit
nothing.

## Step 9 - review before ready

A Codex `models.deep` runs it through
`codex:codex-rescue` as step 6 does for the gate-runner.
