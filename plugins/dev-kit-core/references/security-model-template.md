# Security model template

Fill the block below into `docs/global/project/SECURITY.md`. This is the project threat model;
`PHASE/reviews/SECURITY.md` is the per-phase audit and a different file. Answer from the repo and
what the operator has already said, and ask only about what those do not show. Keep the result to
one page. Write "unknown" for what nobody has answered, and list a risk as accepted only when the
operator accepted it.

```markdown
# Security model: <project>

## Who uses it and where it runs
<Users and their trust level. Where it is deployed and what is reachable from where.>

## What we protect
<Data and capabilities that would hurt to lose, leak or have altered, most important first.>

## Who might attack, and how they reach it
<Realistic attackers, and the entry point each one has.>

## What we accept on purpose
| Accepted risk | Holds while | Accepted by, date |
|---|---|---|
| <what we do not defend against> | <checkable fact, e.g. "no public site"> | <who, YYYY-MM-DD> |
```
