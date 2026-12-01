---
name: technical-prose
description: Plain, literal technical prose without AI tells. Use when writing or editing docs, a README, a commit message, a PR or issue body, a review comment or a code comment, or when asked to unslop text. Not for fiction, verse, book prose or translation.
---

# Technical prose

Technical prose is **literal**: each sentence states something the reader can
check, in the plain word for it. A reader of a doc, a commit message or a PR
body reads for facts, and a word that carries none costs them a reread.

## Steps

1. **Draft the text, or read the text to edit.** Keep its meaning, its facts,
   and the tone it has or the user asks for. Leave code, commands,
   identifiers, quoted text and error messages as they are. Where the
   repository's own style guide or another loaded skill, such as pr's
   template, differs from a rule here, follow it.
2. **When you edit text you did not write, or are asked to unslop text**, also
   read [tells.md](tells.md): the words, punctuation and formatting that mark
   text as machine-written.
3. **Scan each sentence you wrote or changed against every rule below**, and
   against tells.md once step 2 has loaded it, and rewrite each sentence a
   rule applies to. Leave the rest, unless asked to unslop it: then scan all
   of it. You are done when a pass over the sentences you scanned applies no
   rule.

## Rules

- **What it does.** Name the mechanism or the number, not how it feels. Cut a
  sentence that could appear unchanged in another project's docs.
- **Every phrase carries a fact.** *To* for *in order to*. The claim itself for
  *it is important to note that*.
- **One idea per sentence.** Split a sentence the reader has to reread.
- **Active voice.** Name the actor, unless it is unknown or does not matter.
- **Whole sentences.** Keep the articles and verbs. Spell out arrows and
  shorthand such as *w/* or *b/c*.
- **The fact last.** End a sentence on its fact, and cut a trailing *-ing*
  phrase that adds none, such as *…, ensuring reliability*.
- **One name per thing.** Once you name something, use that name each time. A
  second name reads as a second thing.
- **The literal phrase.** Where a literal phrase exists, use it in place of a
  metaphor, an aphorism, a figurative verb, or code described as if it thinks
  or wants.
- **The point, stated.** Say the point itself in place of *not just X, but Y*.
- **As many items as there are.** List the real count, not three for rhythm.
  Write *from X to Y* only where X and Y sit on a real scale.
- **The number.** Give the number, or a stronger verb, in place of an adverb:
  *40 ms, down from 300 ms* for *much faster*.
- **The source.** Name who says so in place of *experts believe* or *studies
  show*, or cut the claim.
- **A hedge only where you are unsure.** Hedge what is uncertain, once, and
  say what would settle it. State the rest.
- **A specific ending.** End on a plan or a fact, in place of a summary of what
  the text already said.
- **The answer first.** Open on the answer or the finding, with no praise or
  agreement before it (*Great question*, *You're right*). Close on the last
  fact or plan, with no offer of more help (*Let me know if…*, *I hope this
  helps*).
