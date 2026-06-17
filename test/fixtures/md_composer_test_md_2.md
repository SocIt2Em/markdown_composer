---
title: Composer Fixture Two - Operations Runbook
slug: composer-fixture-two
fixture_id: md_composer_test_md_2
category: operations
status: published
owner_team: platform
incident:
  active: true
  severity: warning
  region: eu-west
systems:
  - name: API Gateway
    state: online
  - name: Authentication Service
    state: degraded
  - name: Storage CDN
    state: offline
---

# Operations Runbook

Icon::-server-cog(role:icon)
Badge::-Runbook.info(role:badge)

Generated {{ system.currentDateTime | default: "during test execution" }} for {{ tenant.name | default: "Test Tenant" }}.

{% if incident.active %}
Alert::-Active incident in {{ incident.region }}.warning(role:alert)
{% endif %}

## Status Summary

This summary should be easy to select as a compact alert block. It includes links to [status](/status), [incidents](/incidents), and [runbooks](/runbooks).

| System | State | Severity | Runbook |
|--------|-------|----------|---------|
| API Gateway | online | success | [Gateway](/runbooks/api-gateway) |
| Authentication Service | degraded | warning | [Auth](/runbooks/authentication) |
| Storage CDN | offline | error | [Storage](/runbooks/storage-cdn) |

### API Gateway

Directive::-runbook-panel(role:directive target:accordion)
Icon::-server.primary(role:icon)
Badge::-Online.success(role:badge)
Status::-online.success(role:status)

Edge proxy handling production traffic normally.

Rate limiting, WAF rules, and circuit breakers are active.

```bash
curl -fsS https://status.example.test/api-gateway
```

#### Gateway Checks

Validate `$error_rate < 0.01$` before marking the gateway stable.

##### Gateway Deep Link

[Gateway deep diagnostics](/runbooks/api-gateway/deep-diagnostics)

### Authentication Service

Directive::-runbook-panel(role:directive target:accordion)
Icon::-shield.warning(role:icon)
Badge::-Maintenance.warning(role:badge)
Status::-degraded.warning(role:status)

OAuth provider is degraded during key rotation.

Escalate if token refresh errors exceed 2 percent for five minutes.

> MFA remains enforced for owner and admin roles.

#### Token Refresh State

```mermaid
stateDiagram-v2
  [*] --> Valid
  Valid --> Expiring: ttl_under_threshold
  Expiring --> Refreshing: refresh_requested
  Refreshing --> Valid: success
  Refreshing --> ReauthRequired: failure
  ReauthRequired --> [*]
```

##### Auth Failure Formula

$$
refresh\_failure\_rate = failed\_refreshes / total\_refreshes
$$

### Storage CDN

Directive::-runbook-panel(role:directive target:accordion)
Icon::-hard-drive.error(role:icon)
Badge::-Incident.error(role:badge)
Status::-offline.error(role:status)

EU-West upload path is offline. Cached reads continue from edge.

![Storage incident map](https://images.unsplash.com/photo-1451187580459-43490279c0fa?w=640&h=360&fit=crop)

[Open storage dashboard](/runbooks/storage-cdn)

#### CDN Failover Steps

1. Confirm origin health.
2. Shift uploads to backup region.
3. Watch `$cache_hit_ratio >= 0.85$`.

##### CDN Recovery Exit

Exit only after two consecutive green checks.

## Escalation Matrix

Use this section for table, list, and link extraction tests.

| Severity | First Responder | Escalation | SLA |
|----------|-----------------|------------|-----|
| info | Support lead | Platform lead | 1 business day |
| warning | On-call engineer | Incident commander | 30 minutes |
| error | Incident commander | CTO | 10 minutes |

### Communication Checklist

Directive::-escalation-item(role:directive target:checklist)

- Post update in [incident channel](/channels/incidents).
- Notify customer support.
- Add timeline entry.
- Confirm owner handoff.

### Customer Notice

Directive::-escalation-item(role:directive target:notice)
Alert::-Customer-facing notice required.error(role:alert)

Use plain language and include next update time.

#### Notice Approval

The notice requires approval when `$severity >= warning$`.

##### Notice Archive

Archive the final public update after incident closure.

## Historical Incidents

### 2026-04-20 Queue Delay

Directive::-incident-history(role:directive target:timeline)
Badge::-Resolved.success(role:badge)

Background queue latency exceeded SLA for 18 minutes.

### 2026-03-12 Search Outage

Directive::-incident-history(role:directive target:timeline)
Badge::-Resolved.success(role:badge)

Search indexing stopped after a failed schema migration.

## Incident State Machine

```mermaid
stateDiagram-v2
  [*] --> Detected
  Detected --> Triage
  Triage --> Mitigating
  Mitigating --> Monitoring
  Monitoring --> Resolved
  Resolved --> Postmortem
  Postmortem --> [*]
```

$$
mttr = resolved\_at - detected\_at
$$

## Fenced Structured Data

```yaml
runbook:
  owner: platform
  severity_order: [info, warning, error]
  contacts:
    primary: on-call@example.test
    secondary: incident-command@example.test
```

```json
{
  "checks": [
    {"name": "api_gateway", "expected": "online"},
    {"name": "auth", "expected": "degraded"},
    {"name": "storage", "expected": "offline"}
  ]
}
```

## Raw HTML Fragment

<aside data-role="notice" data-severity="warning">
  <p>HTML-aware source tests should see this notice only when HTML input or raw HTML nodes are enabled.</p>
  <a href="/incidents/eu-west">Incident details</a>
</aside>

## Draft Cleanup

### Draft H4 To Remove

Directive::-cleanup-target(role:directive target:remove)

This H4 section is deliberately nested for remove-content and target tests.

#### Internal Debug Trace

This H4 child should be removable by `heading_4_section where title:contains("Internal")`.

##### Debug Trace Leaf

This H5 child verifies deep removal and descendant preservation behaviour.
