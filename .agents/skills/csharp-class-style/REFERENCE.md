# C# Class Refactor — Reference

Detailed before/after examples and the full review checklist.

## Principle 4 — Business-Meaningful Method Names

### Rename generic mapping methods

*Before*:
```csharp
private int MapWriteError(StatusCode status)
{
    if (status == StatusCodes.BadNodeIdUnknown || status == StatusCodes.BadNodeIdInvalid)
        return (int)OPCErrors.OPCUnknownItemID;
    if (status == StatusCodes.BadWriteNotSupported || status == StatusCodes.BadNotWritable || status == StatusCodes.BadUserAccessDenied)
        return (int)OPCErrors.OPCBadRights;
    if (status == StatusCodes.BadTypeMismatch)
        return (int)OPCErrors.OPCBadType;
    if (status == StatusCodes.BadOutOfRange)
        return (int)OPCErrors.OPCRange;
    return (int)OPCErrors.E_FAIL;
}
```

*After*:
```csharp
private int MapUaWriteStatusToOpcError(StatusCode status)
{
    return status switch
    {
        _ when status == StatusCodes.BadNodeIdUnknown || status == StatusCodes.BadNodeIdInvalid => (int)OPCErrors.OPCUnknownItemID,
        _ when status == StatusCodes.BadWriteNotSupported || status == StatusCodes.BadNotWritable || status == StatusCodes.BadUserAccessDenied => (int)OPCErrors.OPCBadRights,
        _ when status == StatusCodes.BadTypeMismatch => (int)OPCErrors.OPCBadType,
        _ when status == StatusCodes.BadOutOfRange => (int)OPCErrors.OPCRange,
        _ => (int)OPCErrors.E_FAIL,
    };
}
```

### Rename data-type mapping

*Before*: `MapDataTypeNodeId(NodeId)`  
*After*: `MapDataTypeNodeIdToBuiltInType(NodeId)`

---

## Principle 1 — LINQ over Loops

### Building a collection from an array

*Before*:
```csharp
var parts = new List<string>();
for (int i = 1; i <= branches.Length; i++)
{
    if (branches.GetValue(i) is string part)
    {
        parts.Add(part);
    }
}
path = string.Join(".", parts);
```

*After*:
```csharp
path = string.Join(".",
    Enumerable.Range(1, branches.Length)
        .Select(i => branches.GetValue(i) as string)
        .Where(part => part != null));
```

### When NOT to use LINQ

If a loop already does a single pass with O(1) lookups and side effects, don't replace it with LINQ + an intermediate collection. That adds allocations and a second iteration without improving clarity.

*Keep this as-is* (single loop, dictionary lookup, side effect):
```csharp
for (int k = 1; k <= numItems; k++)
{
    var item = GetOPCItemInternal(serverHandles.GetArrayValue<int>(k));
    if (item != null && !item.IsActive)
    {
        group.RemoveMonitoredItem(item);
    }
}
```

Don't replace it with:
```csharp
// WORSE: HashSet allocation + second iteration over _itemsList
var handlesToDeactivate = new HashSet<int>();
for (int i = 1; i <= numItems; i++)
    handlesToDeactivate.Add(serverHandles.GetArrayValue<int>(i));

_itemsList
    .Where(i => handlesToDeactivate.Contains(i.ServerHandle) && !i.IsActive)
    .ToList()
    .ForEach(group.RemoveMonitoredItem);
```

Use LINQ when it eliminates an intermediate collection or combines filter/project in one readable pass. Keep the loop when it's already the simplest, most efficient form.

---

## Principle 6 — Behavior Over Anemic Models

### Extract factory to eliminate duplication

`UAItems.AddItem` and `UAItems.AddItems` both constructed `UAItem`, registered it in three dictionaries, and optionally triggered `EnsureSubscription()`. Extracted a factory:

```csharp
internal UAItem CreateItem(UAGroup group, string itemId, int clientHandle)
{
    var server = group.Parent;
    if (server == null || server.NodeCache?.GetByItemId(itemId) == null)
        throw new ArgumentException($"Item ID '{itemId}' is not known to the server");

    if (_itemsByItemId.ContainsKey(itemId))
        throw new ArgumentException($"Item '{itemId}' already exists in the group");

    var item = new UAItem(group, itemId, server.GenerateServerHandle())
    {
        ClientHandle = clientHandle,
        IsActive = DefaultIsActive,
        RequestedDataType = DefaultRequestedDataType,
    };
    _itemsList.Add(item);
    _itemsByHandle[item.ServerHandle] = item;
    _itemsByItemId[itemId] = item;

    if (item.IsActive)
        group.EnsureSubscription();

    return item;
}
```

Both `AddItem` and `AddItems` now call `CreateItem`.

---

## Principle 2 — No Trivial One-Liner Helpers

Delete helpers that only wrap a single call without adding business logic. Inline at the call site.  
*Example from session*: `OPCErrorMapper.IsSuccess(int)` and `IsFailure(int)` are public API members kept for compatibility, but are not called internally — consider removing if they are truly unused.

---

## Principle 5 — Pure Functions Over Void Mutators

Move mutation behavior onto the entity as a method. Don't create standalone `void UpdateX(item, value)` helpers — that's an anemic-model smell that violates Principle 6.

*Before*:
```csharp
// Standalone void mutator — an anemic-model smell
void UpdateItemValue(UAItem item, object value)
{
    item.Value = value;
}
```

*After*:
```csharp
// Behavior lives on the entity itself
internal void UpdateValue(object value)
{
    _value = value;
}
```

If a new value must be returned rather than mutated in place, make it a pure function:

```csharp
// Pure function — returns new value, caller assigns
UAItem WithValue(object value)
{
    var clone = (UAItem)MemberwiseClone();
    clone._value = value;
    return clone;
}
```

---

## Principle 3 — No Complex Record DTOs

Do not create `record` types solely to pass parameters or return values. Use plain classes, tuples, or existing domain types instead.

---

## Full Review Checklist

- [ ] No `ResolveXXXX`/`BuildYYYYY`/`MapZ`-style generic names remain where a business name fits
- [ ] No `if/else` chains that could be switch expressions
- [ ] No loops that could be LINQ (unless mutable state or `await` is present)
- [ ] No `void` argument-mutating helpers that could be pure functions
- [ ] No duplicated entity-creation logic across methods
- [ ] `ref` parameters are not captured inside lambdas (copy to local first)
- [ ] `dotnet build` succeeds with 0 errors on all target frameworks
- [ ] Existing integration tests pass against the live server
