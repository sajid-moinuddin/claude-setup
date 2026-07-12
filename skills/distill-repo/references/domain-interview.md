# Domain Interview Discipline

Read this when running Phase 7 — the moves for sharpening the seeded glossary with the user. Work through the `(unverified)` terms a few at a time, updating `docs/llm/domain-glossary.md` inline as each resolves — don't batch edits to the end.

## The moves

- **Challenge conflicts.** When the user's answer contradicts a definition already in the glossary, call it out immediately: "The glossary defines 'cancellation' as X, but you seem to mean Y — which is it?"
- **Sharpen fuzzy language.** When the user answers with a vague or overloaded word, propose a precise canonical term: "You're saying 'account' — do you mean the Customer or the User? Those are different things."
- **Stress-test with scenarios.** For each relationship between terms, invent a concrete edge-case scenario that forces the user to be precise about the boundary: "A customer cancels after the shipment is dispatched — is that still a Cancellation, or a Return?"
- **Cross-reference the code.** When the user states how something works, check whether the code agrees; surface contradictions: "The code cancels entire Orders, but you said partial cancellation is possible — which is right?"

## Verification bar

Remove a term's `(unverified)` marker only when its definition survived at least one challenge or scenario. A term the user merely nods through stays `(unverified)`.

When an answer reveals a decision that is hard to reverse, surprising without context, and the result of a real trade-off, note it in the wrap-up as an ADR candidate — but writing ADRs is beyond this skill's scope.
