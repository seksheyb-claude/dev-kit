# Test plans and reports

Leave out a section that has nothing to say, but always list what was not tested.

## Test plan

- Scope, and what is out of scope
- Cases: behaviour, level (unit, integration, E2E, manual), expected result
- Data and environment needed
- What must be true to stop testing

## Test report

```markdown
# Test Report: {feature}

**Date**: YYYY-MM-DD | **Version**: {commit or version}

## Summary
Passed X, failed X, skipped X, could not run X. Coverage X%, if measured.
Commands: `{command}`

## Findings

### [CRITICAL] {title}
- **Location**: {file:line}
- **Steps**: {how to reproduce}
- **Expected**: {result}
- **Actual**: {result}
- **Impact**: {who is affected, and how}
- **Fix**: {recommendation}

### [COULD NOT DETERMINE] {title}
- **Why undetermined**: {for example not reproducible, depends on the environment, information missing}
- **Follow-up**: {what would settle it}

## Not covered
- {behaviour or file}: {reason}
```

## Severity

| Severity | Criteria |
|---|---|
| **CRITICAL** | Security hole, data loss or crash |
| **HIGH** | Major function broken, or performance too poor to use |
| **MEDIUM** | Partly working, and a workaround exists |
| **LOW** | Cosmetic, or a rare case with little effect |
| **COULD NOT DETERMINE** | The evidence does not settle severity or outcome. Record it as this; never move it to another tier |
