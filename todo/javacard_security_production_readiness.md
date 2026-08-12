# Java Card Security Review: AuthorizedManagement, TokenVerification, and Production Readiness

## Why this note exists
You observed that applet installation required `--force` in GlobalPlatformPro. That behavior is a major signal that card lifecycle/security policy must be reviewed before any production use.

---

## 1) What `AuthorizedManagement` means

In GlobalPlatform terms, `AuthorizedManagement` indicates that sensitive card management operations (for example, loading/installing packages/applets) may require explicit issuer authorization controls.

Practical meaning:
- Card management is not meant to be open to any authenticated tooling by default.
- Operations can require extra authorization checks beyond basic secure channel establishment.
- This is intended to prevent unauthorized applet deployment and supply-chain abuse.

Why it exists:
- Protect the card ecosystem from unauthorized code loading.
- Ensure issuer/owner policy is enforced consistently.
- Support controlled deployment workflows.

---

## 2) What `TokenVerification` means

`TokenVerification` indicates the domain can verify cryptographic authorization tokens for management operations.

Practical meaning:
- A management command may only succeed if accompanied by a valid authorization token.
- Token is normally produced by issuer-side infrastructure (often HSM-backed), not by ad-hoc local tooling.
- Token validation is card-side policy enforcement.

Important distinction:
- This is NOT an OAuth/API token.
- It is a cryptographic authorization artifact tied to card keys/policy and command context.

---

## 3) Why `--force` is risky

`--force` is a client-side convenience switch in tooling. It is not a security control.

Risks if your workflow depends on it:
- Bypasses intended authorization path in test/dev conditions.
- Can hide policy/key misconfiguration.
- Creates false confidence that production deployment is “ready.”

Production principle:
- If deployment only works with `--force`, your process is not production-grade yet.

---

## 4) Can this card be used in production?

Short answer: **possibly yes, but only after hardening and governance checks**.

### Use in production is acceptable only if all are true
1. Unique production keys are injected (no default/test keys).
2. Secure channel policy is enforced (commonly SCP03 in modern deployments).
3. Authorized management path is formalized (issuer token service/process).
4. Install/update/delete operations are auditable and role-restricted.
5. `--force` is not required and is prohibited in production pipelines.
6. Lifecycle/state transitions are controlled (and tested rollback paths exist).
7. Incident procedures exist for key rotation/revocation and compromised applets.

### Not acceptable for production if any of these are true
- Default GlobalPlatform keys are still in use.
- Applet lifecycle operations depend on `--force`.
- No issuer token-generation process exists.
- No separation between dev cards and production cards.
- No audit trail for card management actions.

---

## 5) Recommended path from current state to production-safe

### Phase A — Inventory and policy validation
- Capture `gp --info`/`gp --list` outputs per card batch.
- Document card lifecycle states and enabled privileges.
- Confirm card OS/vendor security guidance for your exact SKU.

### Phase B — Key and channel hardening
- Replace default/test keys with unique production keysets.
- Enforce secure channel usage and reject insecure management sessions.
- Store keys only in approved secrets/HSM systems.

### Phase C — Authorized deployment process
- Define who can approve applet load/install and under what controls.
- Implement/obtain token-generation workflow for authorized operations.
- Gate deployments in CI/CD with signed approvals and logs.

### Phase D — Validation and negative testing
- Verify unauthorized install attempts fail (expected security error).
- Verify wrong-key sessions fail authentication.
- Verify authorized path succeeds without `--force`.
- Run regression after every key/policy change.

### Phase E — Operational readiness
- Define key rotation cadence and emergency revocation process.
- Maintain immutable audit logs for all card-management events.
- Separate dev/staging/prod cards physically and cryptographically.

---

## 6) Decision table (quick)

- If install works only with `--force` -> **Dev/Test only**
- If install works with authenticated secure channel but no authorization governance -> **Pre-production at best**
- If install works via controlled authorized path, with unique keys + audit + policy enforcement -> **Potentially production-eligible**

---

## 7) Immediate TODO checklist for this project

- [ ] Confirm whether default GP keys are still present.
- [ ] Disable `--force` in all scripts/docs intended for deployment.
- [ ] Define a non-force install command path and test it.
- [ ] Classify cards into DEV vs PROD pools.
- [ ] Obtain vendor/issuer guidance for token-based authorized management.
- [ ] Draft key custody and rotation SOP.
- [ ] Add a production readiness gate before any card rollout.

---

## 8) Bottom line

Your card can be production-capable **only** if you operate it under strict key management, secure channel enforcement, and authorized management/token governance.

If your current flow requires `--force`, treat the current setup as development/testing, not production.
