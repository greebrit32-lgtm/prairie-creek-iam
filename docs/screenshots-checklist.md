# Screenshots Checklist

> ⚠️ **Before publishing ANY screenshot:** blur the Gmail-based tenant name everywhere it appears (UPNs, URL bar,
> account menu, tenant name), or add a custom domain first.

## Week 1
- [ ] Tenant overview showing "Prairie Creek ISD" (domain blurred)
- [ ] Emergency access account 01: user profile (no department/job title)
- [ ] Emergency access account 02: user profile
- [x] Global Administrator → Assignments showing both EA accounts (EV-001, 2026-11-14)
- [ ] Company branding (sign-in page)
- [ ] Bulk user import results
- [x] Restricted group members (EV-004, 2026-11-15)
- [x] britt.green overview: 0 roles (EV-003, 2026-11-15)
- [ ] Bluebonnet staff group members after script run (EV-005 has the audit trail; members page screenshot still to take)
- [x] High school and elementary staff groups after script runs (EV-006 members + job-title list, 2026-11-17; EV-007 members + owners, 2026-11-22)
- [x] Audit log entries for group membership changes (EV-005 JSON + 3 screenshots, EV-006 CSV, EV-007 JSON)
- [ ] Static groups list

## Week 2
- [x] P2 trial active, 100 licenses (EV-008, 2026-11-23)
- [ ] Recurring billing / trial end date on the subscription details page (subscription not shown under Your products yet)
- [x] Dynamic group rule validation: break-glass excluded (EV-009, 2026-11-24)
- [x] Dynamic group members, 36 (EV-009, 2026-11-24)
- [x] P2 assigned to the group, 64 of 100 available (EV-010, 2026-11-24)
- [ ] Optional: Entra group Licenses page showing P2 state (EV-010 second view)
- [x] SSPR Properties (before: empty group; after: P2 Licensed group), Authentication methods, Registration, Notifications, Administrator Policy (EV-012, 2026-11-28)
- [x] SSPR live test: reset confirmation + SSPR audit log (EV-012, 2026-11-28)
- [x] Password protection: custom banned list + smart lockout (EV-013, 2026-11-28)
- [ ] Optional: banned-word rejection as britt.green (try "Bluebonnet1!")
- [ ] Registration campaign (deferred; first cut if behind)
- [x] CA004 and CA005: creation, policy list, policy details, edit views; CA004 missing-session finding and fix (EV-015, 2026-11-29)
- [x] What If: sign-in risk Medium, user risk High, break-glass at maximum risk (EV-015, 2026-11-29)
- [x] Sign-in log (success + 50126 failure): Conditional access and Report-only tabs; CA004, CA005, CA007, CA008 switched On (EV-017, 2026-12-02)
- [x] Named location "US only"; CA006–CA009 configs, grants, network, session, CA007 conditions check (EV-016, 2026-11-30)
- [x] What If: restricted user abroad/home, regular user abroad, break-glass abroad (EV-016, 2026-11-30)
- [x] Dynamic campus groups: Bluebonnet form, rule, validation, members, overview; High School twist (wrong rule caught, fixed validation, overview) (EV-018, 2026-12-03)
- [x] Gradebook: registration, app roles, group assignments, assignment required, Edit Assignment (Teacher); students dynamic group validation + 10 members; Graph assignment output (EV-019, 2026-12-04)
- [x] Grants Portal: properties (assignment required), users and groups (restricted only), Lucia vs Hannah Applications, britt.green My Apps + passkey interrupt + direct-link SSO limitation; Graph output (EV-020, 2026-12-05)
- [x] Admin units: Bluebonnet + High School properties, rule, users, scoped Helpdesk assignments (Sandra, Gloria); restricted management AU properties + 4 users; Lucia password reset blocked (EV-021, 2026-12-06)
- [x] Mover test: Brent Holloway AUs + groups before, department change, groups after (static remains), AUs after, groups after static removed (EV-022, 2026-12-06)
- [x] Agent ID day 1: Entra agents overview (508 registry / 0 identities), M365 agent registry, blueprints (0), lifecycle policy (default disabled), User settings before/after (agent blueprints Yes → No), audit entry, blueprint overview/properties, linked identity, sponsors before/after on blueprint, principal and identity, identity no permissions (EV-023, 2026-12-08)
- [x] Owners: 3 campus staff groups, PCISD Gradebook (2), Grants Portal (2), audit Add owner to group / service principal (EV-025, 2026-12-15)
- [x] Restricted group access review: reviewer decisions, group members after apply, restricted AU before/after Lucia removed (EV-026, 2026-12-16)
- [x] PIM: Helpdesk Admin role settings (modified + details), Sandra Eligible (Bluebonnet), Active tab before/after removing her permanent assignment, Sandra's My roles (eligible, active empty, activated with end time), request Pending approval, Resource audit timeline (EV-027, 2026-12-17)
- [x] Deleted-user incident: Active tab after delete, audit log Delete user by britt.admin, Eligible intact after restore, Sandra permanent Active restored (EV-028, 2026-12-17)
- [ ] (optional) PIM approval row details (justification); Sandra's Expired assignments after 10:50; Sandra's AU membership and Bluebonnet group ownership after restore
- [ ] (optional) Lucia decision Details showing the justification text; review Overview showing Applied
- [ ] Audit entries for the second app owners (Marcus Whitfield, Lorraine Medford); open one "Add owner to group" Failure and capture the full Status Reason

> Tip: screenshots outside full-screen mode, personal tabs closed; type only the filename in the Save box.
