# STE writing rules

This file gives the rules for ASD-STE100 Simplified Technical English (STE). The plugin's output files follow it when `.claude/workflow.json` sets `writingStyle` to `"ste"`.

## Content rules

- Give all the relevant information. Do not remove information to make the text shorter.
- Write the answer or the result first.
- Write each fact one time only.
- Do not write an introduction, a summary of the text or a repeat of the question.
- Do not describe each step that you did. Give the results, the decisions and the actions that the owner must do.
- Do not write words that have no function.
- Use lists or tables only for content that is a list or a table.
- Give full error output, test failures and security warnings without change.

## STE rules

- Write one instruction in each sentence. Use the imperative form for instructions.
- Use a maximum of 20 words in an instruction and 25 words in a description.
- Use the active voice.
- Use simple verb tenses: present, past and simple future.
- Use one word for one meaning. Use the same word each time for the same thing.
- Use approved STE words where possible. Use technical names (file names, commands, code identifiers) without change.
- Do not use phrasal verbs or "-ing" forms as nouns or adjectives.
- Use articles ("a", "an", "the") before nouns.
- Write a warning or a caution before the instruction that it applies to.

The ASD-STE100 specification gives the approved words and their meanings. ASD publishes it at www.asd-ste100.org. This file does not copy the dictionary.

## Text that STE does not change

Other tools and people read the text in this list. Keep it exactly as it is:

- Paths and file names.
- Commands and their flags.
- Code identifiers and code blocks.
- JSON keys and JSON values.
- Quoted trigger phrases.
- Front matter keys.
- Ledger status markers and ledger column names.
- Plan field names, for example **Branch:**.
- The conventional-commit `type:` prefix.
- Test names that are code.
- Quoted text from other people.
