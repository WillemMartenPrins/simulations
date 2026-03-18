# DRL Security Scan Suppression Guide

This guide explains how to suppress Semgrep security findings in DRL (Drools Rule Language) files when you have a legitimate reason to bypass specific security checks.

## When to Suppress

Suppressions should **only** be used when:
- ✅ You have a documented regulatory or business exception
- ✅ The pattern is required for certified legacy compatibility
- ✅ The violation is a false positive
- ✅ The suppression has been reviewed and approved

**Never suppress without justification!**

## Suppression Methods

### 1. Suppress a Specific Rule on One Line (Recommended)

Use inline `nosemgrep` comments with the exact rule ID:

```drl
insert(new ClinicalFact("ALLOW")); // nosemgrep: drools.insert.allowlist
```

**Benefits:**
- Suppresses only this line
- Suppresses only that specific rule
- Fully auditable
- Easy to search and review

### 2. Suppress Multiple Rules on One Line

You can suppress multiple rules explicitly:

```drl
insert(new ClinicalFact("ALLOW")); // nosemgrep: drools.insert.allowlist, drools.wm.mutation
```

### 3. Suppress the Next Line Only

Useful when the comment must be separated from the code:

```drl
// nosemgrep: drools.insert.allowlist
insert(new ClinicalFact("ALLOW"));
```

### 4. Best Practice: Add Justification (Mandatory for Production)

**Always** include a justification comment above the suppression:

```drl
// Regulatory exception:
// This rule mirrors a certified legacy decision table (REF-2023-017)
// nosemgrep: drools.eval.usage
rule "Legacy scoring compatibility"
when
  eval(score > 42)
then
  insert(new Decision("REVIEW"));
end
```

## Available Rule IDs

Use these exact IDs in your `nosemgrep` comments:

| Rule ID | Description | Severity |
|---------|-------------|----------|
| `drools.wm.mutation` | Working memory mutation (insert/update/modify/delete/retract) | ERROR |
| `drools.insert.allowlist` | Insert only allowed for ClinicalFact/ClinicalFeature | ERROR |
| `drools.engine.access` | KieSession/KieRuntime access from rules | ERROR |
| `drools.nondeterminism` | Non-deterministic APIs (time/random/uuid) | ERROR |
| `drools.fact.setter-mutation` | Setter calls on input facts | ERROR |

## Examples

### Example 1: Suppressing Working Memory Mutation

```drl
// APPROVED EXCEPTION: Clinical fact generation for audit trail (JIRA-1234)
// This insert creates immutable audit facts required by regulation
// nosemgrep: drools.wm.mutation, drools.insert.allowlist
rule "Generate audit fact"
when
  $patient : Patient(riskScore > 80)
then
  insert(new ClinicalFact("HIGH_RISK_DETECTED", $patient.getId()));
end
```

### Example 2: Suppressing Non-Determinism (False Positive)

```drl
// FALSE POSITIVE: effectiveDate is an input fact property, not System.currentTimeMillis()
// The pattern match below does not call any time functions
// nosemgrep: drools.nondeterminism
rule "Check effective date"
when
  $config : Configuration(effectiveDate.now() == true)
then
  // ... rule logic
end
```

### Example 3: Legacy Compatibility

```drl
// LEGACY COMPATIBILITY (certified decision table ref: DT-2023-099)
// This setter mutation is required to maintain compatibility with
// the certified legacy system during migration phase (ends Q2 2026)
// nosemgrep: drools.fact.setter-mutation
rule "Legacy compatibility wrapper"
when
  $result : LegacyResult()
then
  $result.setProcessedFlag(true);
end
```

## Suppression Review Process

Before committing suppressions:

1. **Document the reason** - Add a clear justification comment
2. **Get approval** - Suppressions must be reviewed by a senior engineer
3. **Add a ticket reference** - Link to JIRA/GitHub issue for tracking
4. **Set expiration** - For temporary exceptions, add an expiration date
5. **Audit regularly** - Review all suppressions during quarterly security reviews

## Anti-Patterns (DO NOT DO THIS)

❌ **Suppressing without justification:**
```drl
// nosemgrep: drools.wm.mutation
insert(new SomeObject());  // Why is this allowed? Unknown!
```

❌ **Blanket suppression:**
```drl
// nosemgrep  // This disables ALL rules - never do this!
```

❌ **Vague justification:**
```drl
// This is needed
// nosemgrep: drools.wm.mutation
```

✅ **Correct approach:**
```drl
// APPROVED: Audit fact creation required by FDA 21 CFR Part 11 (ticket: SEC-456)
// Expires: 2026-Q2 when new audit system is deployed
// nosemgrep: drools.wm.mutation, drools.insert.allowlist
insert(new AuditFact("USER_ACTION", action));
```

## Questions?

Contact the security team or reference the main repository documentation for more information on DRL security policies.
