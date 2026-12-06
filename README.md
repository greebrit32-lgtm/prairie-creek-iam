# Prairie Creek ISD — Microsoft Entra ID & NIST 800-171 Lab

A hands-on identity and access management (IAM) lab built in a live Microsoft Entra ID tenant for a
**fictional** Texas school district. Every feature is configured by hand in the Entra admin center first,
then verified or automated with Microsoft Graph PowerShell, and **documented as compliance evidence mapped to
NIST SP 800-171 Rev 2** (the standard CMMC Level 2 assesses against).

I'm a 14-year high school teacher moving into IAM. I hold **Microsoft SC-300 (Identity and Access
Administrator)** and **CompTIA Security+ (SY0-701)**. This lab puts those skills into practice and shows how
I build, test, and evidence identity controls.

> **Status: Weeks 1–3 complete, Week 4 next** (5-week plan). 22 evidence items logged so far.

## What this demonstrates

- **Conditional Access:** 9 policies, built in report-only mode, tested with What If and real sign-in logs,
  then enforced. Break-glass accounts are excluded from every policy.
- **A restricted "CUI" group** (Finance & Grants) with its own stricter policies: phishing-resistant MFA,
  U.S.-only sign-in, 4-hour sessions with no persistent browser, and a documented POA&M for device compliance.
- **Least privilege:** separate admin and daily accounts, dynamic groups driven by HR attributes, app roles
  assigned to groups, an app only the restricted group can open (tested with an unassigned user), and campus
  admins scoped to their own campus through administrative units, with CUI-group accounts locked in a restricted management AU.
- **Authentication:** Authenticator with number matching, Temporary Access Pass, passkeys, self-service
  password reset, custom banned passwords, and risk-based policies (Entra ID Protection).
- **Graph PowerShell:** bulk provisioning of 33 users from CSV, group membership automation, and read-only
  evidence scripts. Every script that changes the tenant supports `-WhatIf` dry runs.
- **Audit-ready evidence:** every item has an ID, date, mapped NIST requirements, and a SHA-256 hash of the
  original capture. Findings and limitations are written down, not hidden.

## Status

| Area | Status | What exists |
|---|---|---|
| Tenant, branding, break-glass accounts | ✅ Done | English + Spanish sign-in branding; 2 cloud-only emergency access accounts (EV-001) |
| User provisioning | ✅ Done | 33 fictional users from CSV by script, reconciled against the roster (EV-002); separate non-admin daily account (EV-003) |
| Groups | ✅ Done | Restricted finance group (EV-004); 3 campus staff groups filled by script (EV-005–007); dynamic licensing group (EV-009) |
| Licensing | ✅ Done | Entra ID P2 trial, assigned by group-based licensing (EV-008, EV-010) |
| Authentication methods | ✅ Done | Authenticator, TAP, passkeys (EV-011); SSPR with live reset test (EV-012); banned passwords + smart lockout (EV-013) |
| Conditional Access | ✅ Done | CA001–CA005 baseline + risk policies (EV-014, EV-015); CA006–CA009 restricted set (EV-016); enforcement after sign-in log review (EV-017) |
| Dynamic groups & apps | ✅ Done | Campus dynamic groups (EV-018); Gradebook app roles Teacher/Student (EV-019); Grants Portal restricted to one group (EV-020) |
| Administrative units, scoped roles, mover test | ✅ Done | Campus AUs with scoped Helpdesk Administrator; restricted management AU protects CUI-group accounts (EV-021); mover test: one HR change moved AU, groups and app role, and exposed a stale static group (EV-022) |
| Access packages, guests, access reviews, offboarding | 📅 Week 4 | |
| PIM, logs/KQL, Secure Score, final control mapping & POA&M | 📅 Week 5 | |

## Conditional Access policies

| Policy | What it does | State |
|---|---|---|
| CA001 | Require MFA for 6 admin roles | On |
| CA002 | Block legacy authentication | On |
| CA003 | Require MFA for all users | On |
| CA004 | Require MFA on medium/high sign-in risk | On |
| CA005 | Require risk remediation (secure password change) on high user risk | On |
| CA006 | Restricted group: phishing-resistant MFA (authentication strength) | Report-only: restricted users must register passkeys first, or enforcing would lock them out |
| CA007 | Restricted group: block sign-in outside the U.S. (named location) | On |
| CA008 | Restricted group: 4-hour sign-in frequency, no persistent browser | On |
| CA009 | Restricted group: require compliant device | Report-only: no Intune in the lab, tracked as POAM-001 |

## Compliance evidence approach

- **Framework:** NIST SP 800-171 Rev 2, families 3.1 (Access Control) and 3.5 (Identification & Authentication).
- **Evidence register:** [`evidence/evidence-register.csv`](evidence/evidence-register.csv): each item has an ID,
  date, mapped requirements, method, and a **SHA-256 hash** of the original capture for integrity.
- **Control mapping:** [`compliance/control-mapping.md`](compliance/control-mapping.md): each requirement → lab feature → how it's met → evidence.
- **POA&M:** [`compliance/poam.md`](compliance/poam.md): gaps, risk, and the planned fix.
- **Redaction:** originals stay local (gitignored); only redacted copies are published. Rules in
  [`evidence/README.md`](evidence/README.md).
- **Negative testing, not just screenshots:** e.g. EV-002 reconciles the tenant against the approved roster;
  EV-017 reads real sign-in logs before enforcing policies; EV-020 confirms an unassigned user can't see the restricted app; EV-022 moves a user between campuses and finds the access that didn't follow.
- **Decisions log:** [`docs/decisions.md`](docs/decisions.md): for each feature, the problem, what was set, why, and what I'd improve.

## Scripts (Microsoft Graph PowerShell)

| Script | Changes tenant? | Purpose |
|---|---|---|
| [`New-PcisdUsers.ps1`](scripts/week1/New-PcisdUsers.ps1) | Yes | Bulk-creates users from CSV. Supports `-WhatIf`, skips existing users, random passwords held in memory only (never shown or saved), refuses to run as the wrong account |
| [`Add-PcisdCampusGroupMembers.ps1`](scripts/week1/Add-PcisdCampusGroupMembers.ps1) | Yes | Adds campus staff to their group by department **and** job title. Supports `-WhatIf`, adds only (reports mismatches, never removes), refuses restricted/role-assignable/dynamic groups. First dry run caught students who would have joined a staff group |
| [`Get-BreakGlassEvidence.ps1`](scripts/week1/Get-BreakGlassEvidence.ps1) | No | Captures EV-001 and writes raw + redacted JSON |
| [`Get-UserRosterEvidence.ps1`](scripts/week1/Get-UserRosterEvidence.ps1) | No | Captures EV-002 roster reconciliation |
| [`Get-PcisdAppRoleAssignments.ps1`](scripts/week3/Get-PcisdAppRoleAssignments.ps1) | No | Lists which groups hold which app role on an enterprise app, and whether assignment is required (EV-019, EV-020) |

Practices: delegated sign-in with least-privilege scopes, dry run before every change, no secrets on disk,
tenant-specific values kept in a gitignored local config ([`config/lab.example.psd1`](config/lab.example.psd1)).

**AI assistance:** I use Claude Code as a tutor and pair programmer. It drafted the scripts; I reviewed each one,
ran dry runs, and approved every tenant change before it ran. Portal configuration was done by hand.

## Repo layout

```
scripts/week1–5/   Graph PowerShell, one script per task
data/              Fictional roster CSV
evidence/          Redacted evidence + register (raw originals are gitignored)
compliance/        Scope, NIST 800-171 Rev 2 control mapping, POA&M
docs/              Decisions log, screenshot checklist, SC-300 study log
assets/            Branding images
```

## Related

- **Connect with me:** [LinkedIn](https://www.linkedin.com/in/brittany-green-3b2bab40a)
- [Privacy Analyst Portfolio](https://github.com/greebrit32-lgtm/privacy-portfolio): edtech vendor privacy review,
  privacy impact assessment, incident response tabletop.

---
_All people, organizations, and data are fictional. Educational lab, not affiliated with or endorsed by Microsoft._
