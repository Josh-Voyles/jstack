# TypeScript non-obvious idioms

Compact examples for the patterns in `SKILL.md` that are easy to get subtly wrong. See [**type-system-discipline**](../../dev-mode/references/principles/type-system-discipline.md).

## Branded types via verifying guard (never `as`)

Match `readonly __brand: "X"` consistently and derive the brand only from a verifying type guard:

```ts
type AgentId = string & { readonly __brand: "AgentId" };
const isAgentId = (input: string): input is AgentId => isUUID(input);

function parseAgentId(input: string): AgentId {
  if (!isAgentId(input)) throw new Error(`Invalid agent id: ${input}`);
  return input;
}
```

## Constructive modeling vs. simplest total type

Keep plain `T[]` while operations stay total (`reduce`, `map`). Strengthen only when the loose type forces `!`, `arr[0] as T`, or a "should never happen" throw:

```ts
type NonEmpty<T> = [T, ...T[]];
const isNonEmpty = <T>(arr: T[]): arr is NonEmpty<T> => arr.length > 0;
const newestSession = (sessions: NonEmpty<Session>): Session => sessions[0];

type Pairs<T> = [T, T][]; // even length by construction
type TimeRange = { start: Date; durationMs: number }; // derive end; no start <= end comment
```

Brand `durationMs` only if raw numbers could be confused with durations at call sites, not by reflex.

## Schema conformance when the type comes first

When a TypeScript type already exists (e.g. shared contract or generated interface), annotate the runtime schema with `z.ZodType<T>` so the compiler rejects a validator that proves less than the type:

```ts
type User = { id: string; name: string };
const userSchema: z.ZodType<User> = z.object({ id: z.string(), name: z.string() });
```

## Wire formats and persisted JSON boundaries

- **Wire formats** (proto, JSON-RPC): parse with `ignoreUnknownFields` so forward-compatible fields do not break older clients.
- **Persisted JSON:** store a versioned envelope and parse inside a boundary `try/catch` returning a typed model.
- **No re-validation:** validate once at the boundary (`Record<string, unknown>` stops there) and trust types internally.
