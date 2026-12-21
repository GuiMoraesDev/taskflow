# Scope — <Short Title>

One line: the problem that this work addresses and the reason that it is
necessary now.

---

## In scope

The areas that this plan can change. Give them as paths or subsystems, not as
themes. For example, write "the checkout total calculation in `src/cart/`", not
"pricing".

---

## Out of scope

The areas that the plan must not touch. Be specific about the **tempting** areas.
These are the adjacent problems that each honest reader of the code will want to
fix while they work near them. An out-of-scope list that names only things that
nobody would do has no function.

**Escape hatch:** if a task needs one of these areas, stop. Tell the owner that
the task needs this area. Do not make the plan wider. This file exists to
prevent a silent increase of the plan.

---

## Constraints

The fixed conditions that the tasks must plan around. For example: a release
date, or a schema that cannot migrate yet. Other examples: an API that consumers
outside this team use, or a dependency that the project pins for a reason. Tell
what each constraint limits. Do not only say that it exists.

---

## Definition of done

The conditions that must be true when this plan is complete. Write them so that
a reader can examine them without reading `TASKS.md`. Usually: the owner merged
each pull request, and a test proves each acceptance criterion. You saw each of
these tests fail first.
