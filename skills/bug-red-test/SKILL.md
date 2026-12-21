---
name: bug-red-test
description: Prove that a regression test finds the bug. Watch the test fail against the old behaviour before the fix ships. Use this skill for each change that fixes a defect, and when the user says "add a regression test" or "verify the test fails first".
---

# bug-red-test

A test that you write from the **description** of a bug, not from its
**mechanism**, usually passes with the bug and without it. This procedure finds
the difference between the two types of test.

When `.claude/workflow.json` sets `writingStyle` to `"ste"`, write all the output of this file in STE:
follow `${CLAUDE_PLUGIN_ROOT}/references/ste.md`. With no value or `"plain"`, keep the plain style.
With any other value, keep the plain style and tell the owner one time that the value is not known.

## Procedure

1. **Name the mechanism.** Write one sentence. The sentence gives the exact
   state and the input that cause the wrong behaviour. If you cannot write that
   sentence, you do not understand the bug yet. Read more code. Do not write
   code yet.
2. **Write the test against the mechanism**, not against the symptom. The test
   asserts on the observable result that the mechanism makes wrong.
3. **Make it red.** Write the test before the fix. Alternatively, if the fix is
   already in the code, revert the fix. To revert, `git stash` the fix hunk or
   change the changed line back. Then run the suite and watch the new test fail.
4. **Read the failure.** The test must fail for the reason of the bug. A failure
   from a missing import, a bad fixture or an unrelated assertion proves
   nothing. Then correct the test and do step 3 again.
5. **Restore the fix.** Run the suite again. Make sure that it is green.
6. **Record it** in the session log. Write what the defect was. Write that the
   test failed against the old behaviour.

## Do not

- Do not skip step 3 because you think that the test "obviously" covers the
  bug. Step 3 is there to examine that belief.
- Do not keep the revert in the code. Make sure that the tree has the fix again
  before the gates run.
- Do not name the test after the plan or the ticket. The name gives the
  behaviour: `it("appends the username on a drop")`, not `it("fixes TASK-3")`.
