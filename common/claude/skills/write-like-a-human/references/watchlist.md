# Watchlist

The words and phrases that currently give machine prose away. The rules in `SKILL.md` describe habits that stay true across model generations. The strings below are the perishable part: each generation of models drops some and picks up others, so this file is the one that needs resyncing (see "Keeping this skill current" in `SKILL.md`).

The revisions this file was last synced against are recorded in the header of `source-digest.txt`.

## How to read it

A single hit means nothing. "Crucial" is an ordinary word, and people wrote "serves as" long before 2022. What gives text away is a cluster: several of these in one paragraph, or the same one again and again.

The list is literal. A word being overused does not make its synonyms suspect, and replacing a listed word with a near neighbour only moves the problem. When you find a cluster, go back to the rule it belongs to and rewrite the sentence around the fact it was avoiding.

Sense matters too. "Underscore" the character, "landscape" the view from a hill and "key" the thing that opens a door are all fine. The entries below are about the figurative uses.

Spellings follow the source, which is American. The British forms (emphasising, symbolising, prioritise) count the same.

## Significance and legacy (rule 1)

- stands as, serves as
- is a testament to, is a reminder of
- a crucial / pivotal / vital / significant / key role or moment
- underscores / highlights its importance or significance
- reflects broader, part of a broader movement
- symbolizing its ongoing / enduring / lasting
- contributing to the, setting the stage for, marking / shaping the
- represents / marks a shift, key turning point
- evolving landscape, focal point, indelible mark, deeply rooted
- "this distinction matters because", "the distinction is important because"
- generated debate, prompted broader reflection, raising questions about, shaped discussions
- plays a role in the ecosystem, solidified its role as a hub

## Tacked-on analysis (rule 2)

Usually a trailing clause that starts with one of these:

- highlighting, underscoring, emphasizing
- reflecting, symbolizing
- ensuring, contributing to, facilitating
- cultivating, fostering, enhancing, encompassing
- demonstrating, illustrating, confirming (the ongoing relevance of something)
- valuable insights, align with, resonate with

## Vague connection (rule 3)

- in connection with, connected with, connected to
- in association with, associated with
- particularly associated, widely associated

## Vague attribution (rule 4)

- industry reports, observers have cited, experts argue, some critics argue
- several sources, several publications, when there are one or two
- reviewers, scholars, in the plural, when one person is cited
- "such as" in front of a list that is in fact complete

## Describing the sources (rule 5)

- independent coverage, significant coverage
- local / regional / national media outlets; music / business / tech outlets; trade publications
- cited in, featured in, profiled in, "and other outlets"
- written by a leading expert
- maintains an active social media presence, a strong digital presence
- [records / filings / listings / databases / a website] identify, list or describe X as
- is listed in, "his professional profile lists"

## Formula endings (rule 6)

- "Despite its [virtues], X faces several challenges"
- Despite these challenges
- Future outlook, future prospects, challenges and legacy
- In summary, In conclusion, Overall
- section titles of the form "X and Y", above all "Awards and recognition"

## Disclaimers and corrective framing (rule 7)

- "While specific details about X are limited"
- not extensively documented in readily available sources, not widely documented
- based on available information, in the provided search results
- should be treated as X rather than Y
- does not establish that
- should not be confused with (a weaker signal than the two above)

## Avoiding "is" and "has" (rule 8)

- serves as, stands as, marks, functions as, operates as, represents
- boasts, features, maintains, offers, where the meaning is "has"
- refers to, in a sentence that defines the thing itself
- holds the distinction of being
- ventured into X as, began a career as, where "was" would do

Stiff words and the plain ones people use: authored (wrote), relocated (moved), utilized (used), attempted (tried), passed away (died).

## Manufactured contrast (rule 9)

- not only X but also Y
- it is not just X, it's Y
- it's not X, it's Y
- no X, no Y, just Z
- Y rather than X; rather than X, Y

## Vocabulary by era

The source dates these against GPT releases. Other models differ at the edges: Grok leans on words that sound scientific (causal, empirical, correlate) and kept "underscore" into 2026.

- 2023 to mid-2024: Additionally (opening a sentence), boasts, bolstered, crucial, delve, emphasizing, enduring, garner, intricate, intricacies, interplay, key, landscape, meticulously, pivotal, underscore, tapestry, testament, valuable, vibrant
- Mid-2024 to mid-2025: align with, bolstered, crucial, emphasizing, enhance, enduring, fostering, highlighting, pivotal, showcasing, underscore, vibrant
- Mid-2025 to mid-2026: emphasizing, enhance, highlighting, showcasing, plus the source-describing phrases above
- Mid-2026 onwards: challenge, clearer, dependable, echoed, foster, leverage, matters, multifaceted, practical, prioritize, quietly, steady, universally

Also listed without a period: deep dive, meticulous, robust, showcase.

The mid-2026 generation comes with a change of rhythm as well as vocabulary: shorter sentences held to roughly 8 to 20 words, and far more commas and full stops than other punctuation. Rule 13 covers it.

## Promotional register

Common in 2023 to 2025 output and rarer since, but it reads badly whoever writes it:

- boasts a, vibrant, rich, profound
- enhancing, showcasing, exemplifies, commitment to
- natural beauty, nestled, in the heart of
- groundbreaking, renowned, featuring, diverse array

## Chat residue (rule 17)

- Of course! Certainly! You're absolutely right!
- Here is a, here's a more detailed breakdown
- I hope this helps, let me know, is there anything else, Would you like
- [check / verify / confirm] this before [publishing / submitting]
- as an AI language model, as of my last knowledge update
- I'm sorry, but; I cannot X, but I can Y

## Change summaries (rule 20)

- ensured that X adheres to, in compliance with, complies with
- refined, enhanced, enriched, streamlined, improved
- clarity, flow, neutral tone, readability, as the stated reason
- preserved, retained, avoided, ensured, aimed to
- added sourced / verified content, improved attribution
- with independent / secondary / third-party sources

## Messages and replies (rule 21)

- I have carefully reviewed
- I apologize for any inconvenience this may have caused
- If there are specific issues that need to be resolved, please point them out
- I understand your concerns regarding
- Dear [Something] Team; I hope this message finds you well; I am writing to

## Machine artefacts (rules 18 and 19)

- `utm_source=openai`, `utm_source=chatgpt.com`, `utm_source=copilot.com`, `referrer=grok.com`
- `contentReference[oaicite:1]` and similar leaked citation markers
- `↩` around footnotes
- `INSERT_SOURCE_URL`, `INSERT_WEBSITE_URL_HERE`, `[Your Name]`
- links to sub-pages of `example.com`
- dates such as `2026-XX-XX`

## Demoted by the source

The source now files these under "historical indicators": current models do them less, so they say less about where a text came from. The rules that cover them stay, because the habits are still poor writing.

- em dashes used for punch (2022 to September 2026). Newer models over-correct into commas and full stops only, which is the mid-2026 rhythm noted above.
- promotional language (2023 to 2025)
- "In summary" and "In conclusion" paragraphs
- knowledge-cutoff statements and refusals (2022 to 2023)
- elegant variation, from the repetition penalties older models used
- emoji in front of headings and bullets

## Local additions

Tics noticed in real use that the source does not list. Date each entry so a later sync does not drop it, and remove it once the source covers it.

_None yet._
