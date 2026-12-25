[Русская версия](README.ru.md)

# Duplicate Scan Guard

Detect repeated scans and conflicting box assignments in a single in-memory 1C:Enterprise packing session.

```mermaid
flowchart TD
    A["Unit and box"] --> B["Check session map"]
    B --> C{"First valid scan?"}
    C -->|Yes| D["Assign original box"]
    C -->|No| E["Reject and explain"]
    classDef source fill:#e0f2fe,stroke:#0284c7,color:#0c4a6e
    classDef decision fill:#fef3c7,stroke:#d97706,color:#78350f
    classDef outcome fill:#dcfce7,stroke:#16a34a,color:#14532d
    class A,B source
    class C decision
    class D,E outcome
```

## Server-side example

Create one mutable map per session and pass normalized identifiers. A first scan returns `accepted`. A repeat in the original box returns `repeat`. A different box produces `conflict`. Both increment the attempt counter and preserve the original assignment. Blank keys return `invalid` and leave the map unchanged.

```bsl
SessionIndex = New Map;
FirstScan = CZDuplicateGuard.RegisterScan(SessionIndex, "A1", "BOX-1");
SecondScan = CZDuplicateGuard.RegisterScan(SessionIndex, "A1", "BOX-2");
```

**Expected result** — `FirstScan.Accepted = True`, `SecondScan.Accepted = False`, `SecondScan.Decision = "conflict"`, `SecondScan.Owner = "BOX-1"`, `SecondScan.Attempts = 2`.

## Run in 1C:Enterprise 8.3.27.1989

1. Create an empty sandbox infobase without a standard configuration. In Designer, add a common module named `CZDuplicateGuard`.
2. Enable **Server** and, for the client test entry point, **Server call**. Disable **Global**, client contexts, **External connection**, **Privileged** and return value reuse.
3. Paste [the module source](src/Module.bsl) into the common module. In the managed application module, create the startup event handler (`OnStart`) and insert the following line in its body.

```bsl
Message(String(CZDuplicateGuard.RunTests()));
```

4. Update the database configuration and start 1C:Enterprise. A successful run displays **7**. The first failed check raises an exception.

The client entry point is only for this test setup. Disable **Server call** for server-only use.

## Scope

This standalone Chestny ZNAK workflow demo uses fictional data. It makes no external requests or database writes. Keep the map alive in the same server context. This example has no shared storage, locking or cross-terminal synchronization.

[MIT License](LICENSE)
