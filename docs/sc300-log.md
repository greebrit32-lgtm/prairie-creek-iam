# SC-300 Practice Log

## Skills practiced
| Date | SC-300 area | Skill | Portal | Script |
|---|---|---|---|---|
| 2026-11-09–12 | User identities | Emergency access accounts | ✅ | Evidence script (EV-001) |
| Week 1 | User identities | Company branding (incl. browser-language) | ✅ | |
| 2026-11-11–12 | User identities | Create users; bulk operations | ✅ (Hannah Albright) | ✅ New-PcisdUsers.ps1 |
| 2026-11-12 | User identities | Verify users and roles with Graph | | ✅ EV-002 reconciliation |
| 2026-11-15 | User identities | Non-privileged daily account | ✅ britt.green | ✅ read-only check |
| 2026-11-15 | User identities | Create and manage security groups (assigned) | ✅ 2 groups | ✅ Add-PcisdCampusGroupMembers.ps1 |
| 2026-11-16–22 | Monitoring | Read and export directory audit logs (actor, targets, old/new values) | ✅ EV-005–007 | ✅ read-only Get-MgAuditLogDirectoryAudit |
| 2026-11-17–22 | User identities | Repeat attribute-based group fill: High School (6) and Mesquite (4, solo) | ✅ 2 groups | ✅ same script, dry run then real run |
| 2026-11-17–22 | Identity governance (prep) | Group owners vs. members; ownerless group found | ✅ Owners pages | ✅ read-only owner check |
| 2026-11-23 | User identities | Activate and verify license trial (Billing > Licenses) | ✅ EV-008 | |
| 2026-11-24 | User identities | Dynamic membership rule, validate before save, reconcile count | ✅ EV-009 | |
| 2026-11-24 | User identities | Group-based licensing (now in M365 admin center), check for assignment errors | ✅ EV-010 | |

## Review notes
Takeaways from end-of-session practice questions (questions written by my AI tutor; I passed the real SC-300 in Nov 2026).

| Date | Topic | Key takeaway |
|---|---|---|
| 2026-11-15 | Week 1: break-glass accounts, -WhatIf, attribute-based groups, Graph least privilege, separate admin account | `-WhatIf` changes **nothing** (not even disabled accounts); it only previews |
| 2026-11-22 | Week 1 wrap-up: -WhatIf and audit logs, group owners, change tracking, evidence hashes, least-privilege scopes | owners **manage** a group, members **get the access**; no owner never removes access, it means no one is assigned to review it |
| 2026-11-24 | Week 2 Steps 1–2: usage location fallback, role-assignable vs. dynamic groups, reconciliation evidence, M365 admin center license assignment, trial offers | group-based licensing **falls back to the tenant country** when usage location is missing (direct assignment fails). "free with payment details" + 1-year term **auto-converts to paid**; only the 1-month trial term expires on its own. Not all trials are equal: read the fine print |
