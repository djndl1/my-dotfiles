---
name: csharp-class-style
description: "Six C# class-level style principles for clean, maintainable code: LINQ over loops, no trivial one-liner helpers, no complex record DTOs, business-meaningful method names, pure functions over void mutators, and behavior over anemic models. Use when reviewing or writing C# classes."
---

# C# Class Style Principles

Six conventions for writing clean, maintainable C# classes. These are style principles, not a refactoring procedure — apply them when writing new code or reviewing existing classes.

## The Six Principles

1. **LINQ over loops** — Prefer LINQ (`Select`, `Where`, `ToList`, etc.) over `foreach`/`for` loops that build collections, unless the loop carries mutable state or `await`.
2. **No trivial one-liner helpers** — Avoid short helpers that only wrap a single operation unless they embody reusable business logic.
3. **No complex record DTOs** — Don't create record types solely to pass parameters or return values; use plain types or tuples instead.
4. **Business-meaningful method names** — Name methods after domain intent, not generic verbs like `ResolveX`, `BuildY`, `MapZ`, or `Text(args)`.
5. **Pure functions over void mutators** — Avoid `void` methods that mutate passed arguments as standalone helpers. Move mutation onto the entity as a method, or return a new value and let the caller assign it. Standalone `void UpdateX(item, value)` helpers are an anemic-model smell.
6. **Behavior over anemic models** — Prefer entities with behavior (methods that act on their own data) over anemic models with only getters and setters.

## How to Apply

- **Review new classes** against the six principles before committing.
- **Rename generic methods** to express domain intent (Principle 4).
- **Replace value-mapping if-else chains** with switch expressions (Principle 4).
- **Convert collection-building loops** to `Select`/`Where`/`ToArray` (Principle 1).
- **Extract factory methods** when two methods create the same entity similarly (Principle 6).
- **Move standalone mutation helpers** onto the entity as instance methods (Principle 5).
- **Inline trivial one-liner helpers** that wrap a single call without business logic (Principle 2).
- **Verify** — `dotnet build` succeeds with 0 errors; existing tests pass.

## See Also

Detailed before/after code examples and a full review checklist are in [REFERENCE.md](REFERENCE.md).
