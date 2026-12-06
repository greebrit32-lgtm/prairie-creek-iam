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
| 2026-11-28 | Authentication & access | Self-service password reset: scope, methods, registration, notifications, admin policy | ✅ EV-012 | |
| 2026-11-28 | Authentication & access | Test SSPR as a user; read the SSPR audit trail | ✅ EV-012 | |
| 2026-11-28 | Authentication & access | Custom banned passwords and smart lockout | ✅ EV-013 | |
| 2026-11-29 | ID Protection | Sign-in risk policy in Conditional Access (Medium+High → MFA, sign-in frequency every time) | ✅ EV-015 | |
| 2026-11-29 | ID Protection | User risk policy in Conditional Access (High → require risk remediation) | ✅ EV-015 | |
| 2026-11-29 | Authentication & access | What If with simulated sign-in and user risk, incl. break-glass at maximum risk | ✅ EV-015 | |
| 2026-11-30 | Authentication & access | Authentication strengths (phishing-resistant MFA) scoped to a sensitive group | ✅ EV-016 | |
| 2026-11-30 | Authentication & access | Named locations (countries) and location-based block | ✅ EV-016 | |
| 2026-11-30 | Authentication & access | Session controls: sign-in frequency + persistent browser; device compliance in report-only | ✅ EV-016 | |
| 2026-11-30 | Authentication & access | What If with country/IP to isolate one control | ✅ EV-016 | |
| 2026-12-02 | Authentication & access | Read sign-in logs: Conditional access vs. Report-only tabs, error 50126, MFA claim in token; enforce CA004, CA005, CA007, CA008 after review | ✅ EV-017 | |
| 2026-12-03 | User identities | Dynamic user groups: rule syntax (department + jobTitle, -eq/-ne), Validate Rules with positive/negative cases, processing status | ✅ EV-018 | |
| 2026-12-04 | Workload identities | App registration, app roles (Users/Groups), group-based role assignment on the enterprise app, assignment required; verified with read-only Graph | ✅ EV-019 | |
| 2026-12-05 | Workload identities | Non-gallery enterprise app, assignment required, group-only assignment for a CUI app; negative test (unassigned user's My Apps, per-user Applications view) | ✅ EV-020 | |

## Review notes
Takeaways from end-of-session practice questions (questions written by my AI tutor; I passed the real SC-300 in Nov 2026).

| Date | Topic | Key takeaway |
|---|---|---|
| 2026-11-15 | Week 1: break-glass accounts, -WhatIf, attribute-based groups, Graph least privilege, separate admin account | `-WhatIf` changes **nothing** (not even disabled accounts); it only previews |
| 2026-11-22 | Week 1 wrap-up: -WhatIf and audit logs, group owners, change tracking, evidence hashes, least-privilege scopes | owners **manage** a group, members **get the access**; no owner never removes access, it means no one is assigned to review it |
| 2026-11-24 | Week 2 Steps 1–2: usage location fallback, role-assignable vs. dynamic groups, reconciliation evidence, M365 admin center license assignment, trial offers | group-based licensing **falls back to the tenant country** when usage location is missing (direct assignment fails). "free with payment details" + 1-year term **auto-converts to paid**; only the 1-month trial term expires on its own. Not all trials are equal: read the fine print |
| 2026-11-28 | SSPR and banned passwords: admin policy vs. group scope, normalization, registration at sign-in, empty group, break-glass under admin policy | Admin SSPR policy is **separate and always on**: group scope applies to regular users only; admins (incl. break-glass) need 2 methods and can never be scoped out. Banned list: normalize then score (5 points to pass), so it blocks short variants, not every password containing the word. Registration "Yes" = prompted at sign-in |
| 2026-11-29 | Risk policies: user vs. sign-in risk, sign-in frequency every time, risk remediation vs. password change, thresholds, break-glass exclusion | **the cheaper the response, the lower the threshold** (MFA on Medium+High; forced remediation on High only, medium user risk to manual review). risk **is** calculated for admin and break-glass accounts; the **exclusion group** stops the policies, and it is safe only with compensating controls (strong separate credentials, no daily use, sign-in alerts) |
| 2026-11-30 | Restricted CA set: block logic, policy combination, report-only gaps, session controls, phishing-resistant rollout | **sign-in frequency = a timer** (max session length even with the browser open); **persistent browser = whether closing the browser signs you out**. CUI needs both |
| 2026-12-02 | Enforcing CA after report-only review: result tabs, token claims, evaluation order, passkey rollout, user-risk remediation | once a policy is On its result moves to the **Conditional access** tab; CA runs only **after** the password succeeds (a 50126 failure shows every policy Not applied); register passkeys **before** enforcing phishing-resistant MFA |
| 2026-12-06 | Administrative units: dynamic AU rules, AU-scoped roles through PIM, overlap with the CUI group, restricted management AUs | an AU limits **who can administer** users, a group limits **what users can access**. A scoped admin still reaches **everyone** in the AU, including someone who's also in a sensitive group; a **restricted management AU** blocks every admin not scoped to it, even Global Admin |
| 2026-12-06 | Mover test: dynamic vs. static groups on transfer, AU scope follows the user, app roles through groups | **dynamic** groups and AUs follow HR data on their own; **static** groups never re-evaluate, so they're where privilege creep hides. Assign app roles to groups the person will still be in after a move |
