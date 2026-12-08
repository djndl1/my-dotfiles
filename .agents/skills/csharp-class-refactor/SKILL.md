---
name: csharp-class-refactor
description: Apply six class-level C# refactoring principles to improve code quality: LINQ over loops, meaningful method names, behavior over anemic models, pure functions, no trivial one-liner helpers, and no complex record DTOs. Use when refactoring C# classes or reviewing class design.
---

# C# Class Refactor Skill

Apply six design principles to refactor C# classes for clarity, maintainability, and business-aligned naming.

## The Six Principles

1. **LINQ over loops** — Replace `foreach`/`for` loops with LINQ (`Select`, `Where`, `ToList`, etc.) unless the loop carries mutable state or `await`.
2. **No trivial one-liner helpers** — Avoid short helpers that only wrap a single operation unless they embody reusable business logic.
3. **No complex record DTOs** — Don't create record types solely to pass parameters or return values; use plain types or tuples instead.
4. **Business-meaningful method names** — Replace generic names like `ResolveX`, `BuildY`, `MapZ`, or `Text(args)` with names that express domain intent.
5. **Pure functions over void mutators** — Avoid `void` methods that mutate passed arguments as standalone helpers. Move mutation behavior onto the entity as a method, or return a new value and let the caller assign it. Don't create standalone `void UpdateX(item, value)` helpers — that's an anemic-model smell.
6. **Behavior over anemic models** — Prefer entities with behavior (methods that act on their own data) over anemic models with only getters/setters.

## Quick Workflow

1. **Scan for generic method names** (Principle 4) — rename `ResolveXXXX`, `BuildYYYYY`, `MapXXXX` to domain-intent names.
2. **Convert if-else chains** (Principle 4) — replace multi-line `if/else if` value mappings with switch expressions.
3. **Replace loops with LINQ** (Principle 1) — convert `foreach`/`for` that build collections to `Select`/`Where`/`ToArray`.
4. **Extract factory methods** (Principle 6) — if two methods create the same entity type similarly, extract a private `CreateX` factory.
5. **Move mutation onto the entity** (Principle 5) — convert standalone `void UpdateX(item, value)` helpers into instance methods on the entity class.
6. **Remove trivial one-liner helpers** (Principle 2) — inline helpers that only wrap a single call without business logic.
7. **Verify** — `dotnet build` must succeed with 0 errors; existing tests must pass.

## See Also

Detailed before/after code examples and a full review checklist are in [REFERENCE.md](REFERENCE.md).
