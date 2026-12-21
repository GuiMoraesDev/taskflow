---
name: docs-sync
description: Make sure that the docs still describe the code. If the repo keeps diagrams, make sure that the diagrams also describe the code. Use this skill before you call a task that changes behaviour complete, when the user asks to check or update docs, or when a diagram may be out of date.
---

# docs-sync

When `.claude/workflow.json` sets `writingStyle` to `"ste"`, write all the output of this file in STE:
follow `${CLAUDE_PLUGIN_ROOT}/references/ste.md`. With no value or `"plain"`, keep the plain style.
With any other value, keep the plain style and tell the owner one time that the value is not known.

## 1. The checklist

`.claude/workflow.json` `docsChecklist` lists each doc and the subjects that it
owns. Examine each row. Compare each row with the change, not with your memory
of the change.

To verify a claim, grep the symbols, keys, commands and constants that the claim
names. A claim that you cannot verify is a finding. Do not think that it is
true.

Report one row for each surface, with one of these results:

- **still true**.
- **stale**: give the claim and what is true instead.
- **unverifiable**: give the reason.

After an edit, **updated** or **outstanding** replaces **stale**. Report each
row. Do not skip a row without a statement.

## 1a. The glossary, if there is one

`.claude/workflow.json` `decisions.glossary` names the doc that owns the
vocabulary of the repo. When the key has a value, examine the glossary in the
same pass. A change can add a domain term, rename a term, or divide one concept
into two. Such a change has changed the language, and the glossary owns the
language.

Report a term that the code now uses and that the glossary does not define.
Also report a definition that no longer agrees with the code. When the two do
not agree, tell the owner what the code says and what the glossary says. Let
the owner make the decision. The glossary is a decision record. Do not overwrite
it to make it agree with the code.

When the key is absent, skip this section. A repo without a glossary made that
decision. Do not report the absence of a glossary as a gap.

## 2. The diagrams, if there are any

Read `.claude/workflow.json` `diagrams`.

**`maintain: false`, or the key is absent**: this repo does not keep diagrams.
Skip all of this section. Do not recommend a new diagram. Do not report the
absence of a diagram as a gap. The repo owner already decided to use only text.
If a change really needs a picture to be clear, report this one time as a
finding and let the owner decide.

**`maintain: true`**: the text and the diagrams describe the same runtime. Thus,
when you examine or change one, examine the other in the same pass. A diagram is
documentation. It is not an appendix to the documentation.

An out-of-date diagram is worse than no diagram. No tool type-checks a diagram.
A box with a renamed state shows the old name to each reader. A search for the
new name does not find that box.

The procedure to examine a diagram changes with `diagrams.format`:

| Format | How |
| ------ | --- |
| `excalidraw` | The file is JSON, so you can grep the labels: `python3 "${CLAUDE_PLUGIN_ROOT}/skills/docs-sync/scripts/diagram-text.py" <diagrams.glob>` |
| `drawio` | The file is compressed XML. Grep finds text only if the file is uncompressed. If not, report that a person must examine it |
| `mermaid`, `d2`, `plantuml` | The file is plain text. Read the file directly |

## 3. Who edits a diagram

`diagrams.editedBy` gives the editor. The format gives the default.

**`human`** (canvas formats: excalidraw, drawio, figma): you can read a diagram
and report an out-of-date label. Never write a new label. An edit to the file
does not change the layout, so a longer label goes outside its box. Give the
current text, the correct text and the file. Then keep the item as
**outstanding**, with a 🙋 row in the plan. Never report such a diagram as
fixed.

**`agent`** (text formats: mermaid, d2, plantuml): edit the diagram as you edit
a source file. The rendered output is the item that must be correct.

## 4. Register

Committed text gives the current design. It does not give the conversation that
made the design. It does not give the history that the design replaced.

- Do not write "as requested", "as we discussed" or "here's what I did". Each
  file has readers who were not in the conversation.
- Do not write "previously X, now Y", "no longer used" or "kept for older
  records". Describe what is true now. Sometimes the docs must warn against an
  approach that the repo removed. That warning is a decision. Put it in the
  architecture doc with an ID, not as a note in the source.
- Write each point one time. Write one statement for each point. Use tables
  where possible, not paragraphs. Do not write a summary paragraph. Do not write
  "this document describes".

## 5. Commit shape

A change to diagrams only is a separate `docs:` commit. Do not put other changes
in that commit.
