# Configuration Decisions

Each entry: **Problem** → **What we set** → **Why** → **What I'd improve**

---

## 2026-11-09 — Lab tenant choice
- **Problem:** Microsoft no longer lets free accounts create brand-new Entra tenants.
- **What we set:** Renamed my existing directory to "Prairie Creek ISD" (domain `<tenant>.onmicrosoft.com`; real value in `config/lab.local.psd1`, gitignored).
  Created a dedicated lab admin, `britt.admin@…`, with Global Administrator and MFA.
- **Why:** A dedicated admin account keeps lab work separate from my personal Microsoft account and mirrors
  real practice, where admins use a separate privileged account for admin work.
- **What I'd improve:** Add a custom domain so the default `.onmicrosoft.com` name (which contains my email)
  isn't visible in the portfolio.

## 2026-11-09 to 11-12 — Emergency access (break-glass) accounts
- **Problem:** A bad Conditional Access policy, MFA outage, or lost phone could lock every admin out of the tenant.
- **What we set:** Two cloud-only Global Admins, `pcisd-ea01` / `pcisd-ea02`, on the `.onmicrosoft.com` domain,
  no department or job title, permanent active assignment, Authenticator MFA. Evidence EV-001.
- **Why:** Cloud-only accounts keep working if federation or a custom domain breaks; blank attributes keep them out
  of future dynamic groups; every CA policy will exclude them.
- **What I'd improve:** Move them to phishing-resistant passkeys on separate keys (Week 2), add a sign-in alert
  (Week 5), and test them about every 90 days.

## 2026-11-11 to 11-12 — Bulk user creation from CSV
- **Problem:** 30+ users with consistent attributes are slow and error-prone to create by hand.
- **What we set:** `scripts/week1/New-PcisdUsers.ps1`: CSV-driven, `-WhatIf` dry run, skips existing users, random
  passwords in memory only, forced change at first sign-in, refuses to run as the wrong account. Evidence EV-002
  (roster reconciliation).
- **Why:** Repeatable, auditable joiner process; attributes (department, jobTitle, hire/leave dates) drive later
  group, governance, and offboarding automation.
- **What I'd improve:** A source-of-truth HR feed instead of a CSV; validation for stray whitespace in attributes.

## 2026-11-15 — Separate non-admin daily account (`britt.green`)
- **Problem:** Doing everyday work in a Global Admin account means one phishing click hands over the tenant.
- **What we set:** `britt.green`, IT Staff / District Office, no roles, no groups, no licenses. Evidence EV-003.
- **Why:** NIST 3.1.6 (non-privileged account for non-security work); limits blast radius.
- **What I'd improve:** Regular users can read the Entra admin center by default. Consider "Restrict access to
  Microsoft Entra admin center" (Users → User settings), noting it only blocks the portal, not Graph/PowerShell.
- **Lesson:** Read-only Graph check found jobTitle saved as `"IT Staff "` (trailing space), which would have silently
  broken a future dynamic group rule. Fixed and re-verified. Verify attributes, don't trust the form.

## 2026-11-15 — Restricted static group: "Finance & Grants - Restricted"
- **Problem:** Federal grant data (our CUI stand-in) must be limited to the people who need it.
- **What we set:** Security group, assigned membership, not role-assignable, owner britt.admin, 4 members.
  Evidence EV-004.
- **Why:** Access is granted to groups, not individuals. Membership here is a human decision, not an attribute match,
  so it's static. The owner will confirm members in the Week 4 quarterly access review.
- **What I'd improve:** Tie it to the Grants Portal app (Week 3) and the restricted CA set (Week 2); until then 3.1.1/3.1.2
  are partial. Name uses a plain hyphen (easier in scripts and Graph filters); first save had a trailing space.

## 2026-11-15 — Campus staff groups filled by script
- **Problem:** Adding each campus's staff to their group by hand is slow and easy to forget for new hires.
- **What we set:** `scripts/week1/Add-PcisdCampusGroupMembers.ps1`: matches Department (campus) **and** excludes
  JobTitle "Student"; adds only, never removes (reports mismatches for a human); refuses restricted, role-assignable,
  and dynamic groups; scopes `User.Read.All` + `GroupMember.ReadWrite.All`. Ran for "Bluebonnet Middle School - Staff":
  4 added, re-run skipped all 4.
- **Why:** Repeatable joiner automation; least privilege (membership only, not group settings).
- **Lesson:** The first dry run showed 3 students would join a staff group, because students and staff share the
  campus Department value. Fixed by matching a second attribute. A second dry run exposed the `@($null)` empty-list bug
  (same as EV-002); fixed. Dry runs paid for themselves twice.
- **What I'd improve:** A dedicated attribute for staff vs. student (e.g., employeeType) instead of excluding a job
  title; replace with dynamic groups in Week 3.

## 2026-11-17 — "Prairie Creek High School - Staff" (second campus run) and the missing owner
- **Problem:** Each campus needs its own staff group so campus resources can be granted to a group, not to individuals.
- **What we set:** Created the group by hand (security, assigned, not role-assignable), then ran the same script:
  dry run predicted 6 (2 Campus Admins + 4 Teachers, 4 students excluded), real run added exactly 6. Verified
  independently by filtering Users on Department and comparing job titles to the group. Evidence EV-006.
- **Finding:** The group has **no owner** (its audit log has no "Add owner to group" entry). The portal does **not**
  add the creator as owner automatically: Bluebonnet and Mesquite have owners only because one was added by hand in
  the New group form. An earlier note here and in the EV-005 register row wrongly said it was automatic; corrected
  2026-11-22. Owners exist only when someone sets them on purpose, so it belongs on the group-creation checklist.
- **Why it matters:** Access reviews can be assigned to group owners (Week 4). With no owner there is no accountable
  person for membership; Global Admins can still manage it, so access stays controlled (3.1.1 / 3.1.2 still partial).
- **Decision:** Don't patch one group now. In Week 4, set owners for all three campus groups together, with the campus
  principal (Campus Admin) as business owner, since they know who actually works there.
- **Lesson:** Preview auto-saves markup into the open file. Redact a duplicate (Finder ⌘D), never the capture itself.

## 2026-11-22 — "Mesquite Elementary - Staff" (third campus, done solo)
- **What happened:** Created by hand with an owner added in the form. The script refused to run: "found 0." A read-only
  name check showed the group saved as `"Mesquite Elementary "` (missing " - Staff", plus a trailing space). Renamed by
  typing it fresh; re-check confirmed 27 characters, no trailing space.
- **Lesson:** Third trailing-space incident. The script's exact-name match turned a silent typo into a safe, loud stop.
  Also ran the real command (no -WhatIf) by mistake twice; the name check stopped it before any change. Read the
  command once before Enter: dry run first, always.

## 2026-11-23 — Entra ID P2 trial: which offer to accept
- **Problem:** Weeks 2–5 need P1/P2 features (Conditional Access, ID Protection, PIM, access reviews). The free tier has none.
- **What happened:** The Azure portal Licenses > Try/Buy path no longer gives a card-free trial; it sends you to a
  Microsoft 365 checkout. The first offer found was "one month free with payment details": $10.50/user/month,
  1-year subscription, converting to paid automatically on 2026-12-23. Declined.
- **What we set:** The in-admin-center "Microsoft Entra ID P2 Trial": 1-month term, 100 licenses, $0. The card is
  used only for identity verification, and the trial does not convert to paid. "Try now" stayed disabled until the
  organization's Sold-to address was completed. Evidence EV-008.
- **Why:** Same features, no automatic charge, and it fits the $5 budget rule. Trial ends about 2026-12-23, so
  Weeks 2–5 (and the Agent ID chapter after Week 3) must fit inside it; PIM can move earlier if needed.
- **What I'd improve:** Read the offer's fine print before Next, every time: "with payment details" plus
  "1-year subscription" means auto-renewal. Also check Billing > Licenses, not Your products, to see what the
  tenant owns (Your products filters by billing account).

## 2026-11-24 — Group-based licensing with a dynamic group
- **Problem:** 100 P2 licenses do nothing until assigned. Assigning per user doesn't scale and misses new hires.
- **What we set:** "PCISD - Entra ID P2 Licensed", a Dynamic User security group (not role-assignable, owner
  britt.admin) with the rule `(user.userType -eq "Member") -and (user.accountEnabled -eq true) -and
  (user.userPrincipalName -notStartsWith "pcisd-ea")`. Validated before saving (britt.green in, a student in,
  pcisd-ea01 out). 36 members, reconciled as 38 users − 2 break-glass. P2 attached to the group: 36 assigned,
  0 errors. Evidence EV-009, EV-010.
- **Why:** Joiner/leaver automation for licenses: a new account is licensed on day one, and a disabled account
  drops out of the group and frees its license. Break-glass accounts stay untouched (never-modify rule).
- **Findings:** (1) Microsoft moved group license assignment to the Microsoft 365 admin center in 2026; the Entra
  group Licenses blade is read-only now. (2) Prediction was 2 errors (britt.green and Gmail, made outside the CSV);
  actual 0, likely because group-based licensing falls back to the tenant country when usage location is
  missing (not yet verified). (3) The personal Gmail account now holds a P2 license; review it in Week 5 with its
  Global Admin role. (4) The `pcisd-ea` prefix is now reserved for emergency access accounts.
- **What I'd improve:** Exclude break-glass accounts by an attribute or an exclusion group rather than a name
  prefix, so a naming mistake can't license (or unlicense) the wrong account. Verify usage location with a
  read-only Graph check rather than inferring it.

## 2026-11-27 — Conditional Access prerequisites: break-glass exclusion group, Security Defaults off
- **Problem:** Conditional Access (CA) can't run while Security Defaults is on, and every CA policy must exclude
  the two emergency access accounts so a bad policy can never lock out the whole tenant.
- **What we set:** "CA-Excluded-Breakglass", an assigned (static) security group holding exactly `pcisd-ea01` and
  `pcisd-ea02`, with **no owners on purpose**. Security Defaults set to Disabled ("planning to use Conditional
  Access"). Audit log: Add group 6:23:18 PM, members added 6:23:19 PM, Update security defaults 6:41:50 PM.
  Evidence EV-014 (CA policies 1–3 will be added to the same ID on 2026-11-28).
- **Why:** One exclusion group means each policy excludes the same object, so a new policy can't forget one account.
  No owners because anyone who can add members to this group can exempt themselves from every CA policy; with no
  owners, only admins can change it (least privilege). This is a deliberate exception to "every group gets an owner"
  (unlike the High School staff group, where the missing owner was an accident). Static membership, not dynamic, so
  no rule edit can quietly pull accounts in or out.
- **Findings:** (1) The tenant has had no MFA enforcement since Security Defaults went off at 6:41:50 PM; the gap closes
  when the CA policies are switched on. Record that time. (2) Done a day ahead of schedule while auth methods
  (EV-011) and SSPR (EV-012–013) are still open. (3) Audit log shows "Add service principal" failures
  (SpnValidationException) at 5:42–5:43 PM with successful retries; unrelated, note only. (4) The first redacted
  security-defaults screenshot missed the admin UPN under "Access management for Azure resources"; caught on
  review and boxed out before commit.
- **What I'd improve:** Turn Security Defaults off in the same sitting as creating the report-only policies, to keep the
  gap short. Consider recreating the exclusion group as role-assignable (that setting can only be chosen at
  creation), or putting it in a restricted management administrative unit, so only privileged admins can change its
  members; revisit in Week 5 with PIM. Add a redaction checklist step:
  scan the middle of the page, not just the edges.

## 2026-11-27 — Conditional Access policies CA001–CA003 (created report-only, enforced same night)
- **Problem:** With Security Defaults off, nothing enforced MFA. Admin accounts are the highest-value target, and legacy
  protocols (ActiveSync, IMAP/POP) can't do MFA at all, so they bypass it.
- **What we set:** Three policies, all scoped to All resources and all excluding `CA-Excluded-Breakglass`:
  CA001 requires MFA for 6 admin roles; CA002 blocks legacy authentication (client apps: Exchange ActiveSync and
  Other clients) for all users; CA003 requires MFA for all users. Created in report-only, tested with What If, then
  switched On (~11:49 PM). Evidence EV-014.
- **What If results:** regular user (britt.green) → CA003 only; admin (britt.admin) → CA001 + CA003; break-glass
  (Emergency Access 01) → nothing; admin over Exchange ActiveSync → CA002 block also applies. Each policy hits exactly
  the population it should, and the exclusion holds.
- **Why enforce early:** The plan said On on 12/1. All four tests passed, britt.admin already has MFA, break-glass is
  excluded and proven, and the other users are fictional. Enforcing closed a ~5-hour MFA gap instead of a 4-day one.
  12/1 is now for real sign-in testing and sign-in log evidence.
- **Mistakes caught:** (1) My instructions listed Policy 2's settings right after Policy 1's, so CA001 briefly had
  CA002's client-apps condition and Block. Caught on screenshot review before Create; one policy per page from now on.
  (2) The lockout warning defaults to "Exclude current user"; accepting it would have exempted britt.admin from the
  admin MFA policy. Always choose "I understand… proceed" when the exclusion group already covers emergency access.
  (3) CA003 was first saved-ready with no target resources (a policy that covers nothing); caught before Create.
  (4) CA001 details showed "Client apps: 1 included" — that's how Entra summarizes "not configured" (all client apps).
- **What I'd improve:** Add a sign-in frequency/authentication-strength layer for admins (phishing-resistant MFA) in the
  restricted set on 11/30. Bring the personal Gmail Global Admin under review sooner, since it is now in scope of MFA.

## 2026-11-28 — Self-service password reset (SSPR)
- **Problem:** "I forgot my password" is a top help-desk call, and phone resets let anyone who claims to be a teacher
  get a new password. SSPR makes users prove who they are with a registered method, and every reset is logged.
- **What we set:** SSPR = Selected, scoped to the dynamic group "PCISD - Entra ID P2 Licensed" (break-glass excluded by
  its rule). 1 method required (most fictional users have nothing registered yet; 2 is the target for staff).
  Security questions left off (weakest method, retiring March 2027); all other methods come from the Authentication
  methods policy (EV-011). Registration required at sign-in, re-confirm every 180 days. Users notified on reset; all
  admins notified when another admin resets. Evidence EV-012.
- **Live test:** britt.green reset through aka.ms/sspr in a private window with one Authenticator code; the SSPR audit
  log shows each step through "Reset password (self-service): Success" at 7:50:29 PM.
- **Mistake caught:** the first Properties capture showed Selected with group `00000000-0000-...` (no group saved), so
  SSPR covered no regular users while looking "on." Re-selected, saved, refreshed, recaptured (audit entry 7:27:46 PM).
  Rule: after Save, refresh and confirm the setting stuck. Both captures are kept as found-and-fixed evidence.
- **Open question:** the Administrator Policy page says admins need 1 method, but the banner says admins always need 2.
  Microsoft documents two methods for admins. Check against Microsoft Learn; the portal contradicting itself is worth logging.
- **What I'd improve:** Raise staff to 2 methods once registration is widespread. Admin policy still allows Email and
  SMS (phishable). Break-glass accounts fall under it, so move them to passkeys and add a reset/sign-in alert.

## 2026-11-28 — Custom banned passwords and smart lockout
- **Problem:** Microsoft's global list blocks common passwords, but not ones specific to us. Staff are tempted by
  "PrairieCreek2026!", and attackers guess the district, campus, and mascot names first.
- **What we set:** Enforce custom list = Yes with prairiecreek, pcisd, bluebonnet, mesquite, prairie, creek. Smart
  lockout kept at 10 attempts / 60 seconds. Windows Server AD protection = No (no on-premises DCs). Evidence EV-013.
- **How it really works (learned in the quiz):** Entra normalizes the password (lowercase, 1→l, 3→e, 0→o, @→a), then
  scores it: 1 point per banned word found, 1 per leftover character, 5 needed to pass. So it stops short predictable
  versions ("Bluebonnet1!" = 3 points, rejected) but not every password that contains the word ("B1u3b0nn3t!2026" = 6,
  accepted). A banned list supports MFA; it doesn't replace it.
- **What I'd improve:** Run the rejection test as britt.green (try "Bluebonnet1!") and capture it. Add the mascot and
  street names once those exist in the district story.

## 2026-11-29 — Risk-based Conditional Access: CA004 (sign-in risk) and CA005 (user risk)
- **Problem:** A stolen password plus a clean-looking session gets past static MFA rules. ID Protection (P2) scores two
  kinds of risk: sign-in risk (this sign-in looks suspicious: anonymous IP, impossible travel, password spray) and user
  risk (the account looks compromised: leaked credentials, ongoing anomalies). Each needs a different response.
- **What we set (both Report-only, both exclude CA-Excluded-Breakglass, All users, All resources):**
  CA004 — sign-in risk High+Medium → Require multifactor authentication, session Sign-in frequency = Every time.
  CA005 — user risk High → Require risk remediation, session Sign-in frequency = Every time. Built in Conditional
  Access, not the legacy Identity Protection risk-policy pages (being retired). Evidence EV-015.
- **Why these thresholds:** the cheaper the response, the lower the threshold. An MFA prompt is low friction, so CA004
  catches Medium too. Forced remediation is disruptive and medium user risk is often a false positive, so CA005 is High
  only and medium user risk goes to manual review (Risky users report).
- **Why risk remediation, not "require password change":** password change assumes a password exists; remediation also
  works for passkey/passwordless users (the Week 2 direction for admins and the restricted group). What If shows the
  grant as "Authentication strength – Multifactor authentication": MFA is the first step of remediation.
- **What If (all passed):** sign-in risk Medium → CA003 + CA004 only; user risk High → CA003 + CA005 only; Emergency
  Access 01 with both risks High → 0 policies.
- **Mistake caught:** CA004's Session showed "0 controls selected" after creation: "Every time" never saved. Without it
  a risky sign-in can reuse an earlier MFA claim (or a stolen token's). Fixed, closed, reopened, verified. Second
  setting this weekend that looked done and wasn't; verify-after-save is now a habit, not a tip.
- **Why still Report-only:** CA003 already enforces MFA for everyone, so waiting costs little. Turn On 12/1 with the
  restricted set after reviewing real sign-ins' Report-only tab (CA004/CA005 should show "Not applied" for normal
  sign-ins).
- **What I'd improve:** Add an alert on break-glass sign-ins (the compensating control for their exclusion). Review the
  Risky users / Risky sign-ins reports weekly during the trial.

## 2026-11-30 — Restricted CA set for "Finance & Grants - Restricted" (CA006–CA009) and POAM-001
- **Problem:** The restricted group is the CUI stand-in. Baseline MFA (CA003) is phishable (push fatigue, relay
  pages), works from anywhere, and leaves long-lived sessions; CMMC-style data needs stricter, layered controls.
- **What we set (all Report-only; Include Finance & Grants - Restricted; Exclude CA-Excluded-Breakglass; All resources):**
  - Named location **US only** (Countries by IP, *not* trusted, unknown countries not included).
  - **CA006** Grant = authentication strength **Phishing-resistant MFA** (passkeys are bound to the real site, so a
    relayed code is useless: 3.5.4 replay resistance). Portal: a strength can't be combined with "Require MFA."
  - **CA007** Network Include Any / Exclude US only → **Block**. Block what you don't want; "Include US + Grant" would
    simply ignore foreign sign-ins. Limitation: IP-based, so a US VPN exit defeats it; one layer, not the defense.
  - **CA008** Session only: sign-in frequency **4 hours** + persistent browser **Never persistent** (timer vs.
    "closing the browser signs you out"; both are needed). Never persistent only works with All resources.
  - **CA009** Grant = require compliant device, **Report-only permanently**: no Intune, so no device can be compliant.
    Logged as **POAM-001** (3.1.18, risk M because CA006–CA008 compensate). Report-only still logs the gap's size.
- **What If (all passed, EV-016):** Lucia (restricted) + Germany → CA003 + CA006/007/008/009; Lucia + US → same minus
  CA007; Britt Green + Germany → CA003 only; Emergency Access 01 + Germany → 0. Country is the only variable between
  A and B; user is the only variable between A and C.
- **Portal notes:** CA007 showed "1 condition selected": the Locations condition counted twice during the Locations →
  Network move (verified nothing else set). CA009 warned that report-only compliant-device policies may prompt macOS/
  iOS/Android/Linux users for a device certificate; proceeded (fictional users), warn real users first.
- **Rollout lesson:** restricted users have no passkeys, so CA006 On would lock them out. Real order: TAP → register
  passkeys → confirm in the registration report → enforce. Decide CA006 enforcement on 12/1 with that in mind.
- **What I'd improve:** Register a passkey for one restricted test user to prove CA006 end to end; add an IP-ranges
  location for the district office if a trusted location is ever needed (never a whole country).

## 2026-12-02 — Enforcing CA004, CA005, CA007, CA008 after report-only review (EV-017)
- **Problem:** Report-only policies protect nothing. They needed real sign-in data, not only What If, before enforcement.
- **Evidence reviewed:** Two britt.green sign-ins to My Apps. A wrong password failed with **50126** before any CA
  evaluation (CA runs only after the first factor). The success met CA003 with an existing MFA claim in the token.
  The Report-only tab showed CA004–CA009 "Not applied" (no risk; not in the restricted group): **no impact on regular staff.**
- **Decision (Britt approved):** **On:** CA007 (geo-block; makes the "block outside the U.S." résumé bullet true),
  CA004 (MFA on medium+high sign-in risk), CA005 (remediation on high user risk), CA008 (4-hour sign-in, no persistent
  browser). **Stay Report-only:** CA006 (restricted users have no passkeys, so On = lockout; real order: TAP → register
  passkeys → registration report → enforce), CA009 (no Intune; POAM-001).
- **Portal note:** The first CA005 save didn't apply (state Report-only, no modified date). Always re-check the policy list after saving.
- **Risk accepted:** CA005 self-remediation depends on users being able to do MFA plus SSPR (EV-012). An at-risk user
  without MFA registered would be blocked. Break-glass is excluded from every policy.
- **What I'd improve:** Do a live restricted-user sign-in (Lucia) to see CA007/CA008 enforce in the log, not only in What If.

## 2026-12-03: Dynamic campus staff groups (EV-018)
- **Problem:** The Week 1 campus groups are static. Someone has to remember to add and remove people when they're hired, change jobs, or move campuses. Forgetting means stale access.
- **What we set:** "Bluebonnet Middle School - Staff (Dynamic)" and "Prairie Creek High School - Staff (Dynamic)", Security, Dynamic User. Rule: `(user.department -eq "<campus>") and (user.jobTitle -ne "Student")`. HR-sourced attributes now drive membership.
- **Why:** If an HR attribute changes, Entra re-evaluates the rule, so access follows the person. This is the "mover" half of joiner-mover-leaver. Excluding by job title keeps students out of staff resources without listing every staff title.
- **Testing:** Validate Rules before saving, with both positive and negative cases (right campus/staff, right campus/student, wrong campus). Bluebonnet = 4, matching the static group. High School = 6.
- **Mistake caught by validation:** First High School rule used `user.userType -eq "student"`. `userType` only holds Member/Guest, and `-eq` selects instead of excludes, so every test user showed Not in group. Fixed before saving. Validate first, always.
- **Portal notes:** The 12/2 Bluebonnet form was never created (Create not clicked); always confirm in All groups. **+ Add members** still shows on dynamic groups, so check **Membership type** on Overview instead.
- **Risk:** Membership depends on clean HR data. A typo in department (or a trailing space, seen in Week 1) silently drops someone. Rule processing can lag minutes.
- **What I'd improve:** Build Mesquite Elementary the same way; retire the static groups after the mover test; set campus principals as business owners (Week 4); use `-in` or an extension attribute if job titles multiply.

## 2026-12-03 to 12-04: Gradebook app roles and group-based assignment (EV-019)
- **Problem:** Apps shouldn't keep their own list of who's a teacher. That list goes stale and nobody reviews it.
- **What we set:** App registration "PCISD Gradebook" (single tenant, no secrets). App roles **Teacher** and **Student** (Users/Groups). On the enterprise app: Teacher → both campus staff dynamic groups, Student → new "PCISD - Students (Dynamic)" (`user.jobTitle -eq "Student"`, 10 members). **Assignment required = Yes**, so unassigned users can't sign in at all. Visible to users = Yes (My Apps tile).
- **Why:** HR attributes → dynamic groups → app role in the token. When someone changes jobs, their Gradebook role changes with no ticket. App registration = the blueprint (role definitions); enterprise app = the district's use of it (who gets in, with which role).
- **Verification:** The portal hid the Role column, and Add Assignment always opens blank (it's a new-assignment form, not the saved one). A read-only Graph script (`scripts/week3/Get-PcisdAppRoleAssignments.ps1`, Application.Read.All) confirmed 3 assignments, correct roles, no duplicates.
- **Portal notes:** Save rule can stay gray on the Validate Rules tab; save on Configure Rules, then Create. A new dynamic group showed "Not started" with 0 members for ~5 minutes before filling.
- **Risk / findings:** (1) britt.admin isn't listed as app owner, so there's no accountable owner yet (fix in Week 4). (2) The Graph session carried ReadWrite scopes consented in Week 1, because consent accumulates. Review and revoke unused delegated permissions in Week 5. (3) Campus admins get Teacher through the staff groups.
- **What I'd improve:** Add a read-only "Grade Reviewer" role for campus admins; name an app owner; build a Mesquite staff dynamic group so elementary teachers get Teacher too (they currently have no Gradebook access).

## 2026-12-05: Grants Portal assigned only to the restricted group (EV-020)
- **Problem:** The Grants Portal holds federal grant data (our CUI stand-in). If anyone in the tenant can sign in to it, a stolen teacher account becomes a path to CUI.
- **What we set:** Non-gallery enterprise app "Grants Portal". **Assignment required = Yes**, assigned only to "Finance & Grants - Restricted" (default role "User", because non-gallery apps come with one built-in role). Visible to users = Yes.
- **Why:** With assignment required, Entra itself refuses tokens to unassigned users, so the app doesn't have to enforce it. Assigning a group (not people) means access follows group membership, which the Week 4 quarterly review will check.
- **Verification (negative testing):** Graph script: one assignment, AppRoleAssignmentRequired = True. Lucia Ferraro's Applications list shows Grants Portal; Hannah Albright's doesn't. Live test: britt.green signed in to My Apps and the tile wasn't there, even though Visible to users = Yes.
- **Limitation (stated honestly):** Opening the User access URL directly gave "App launch failed… not configured for single sign-on". The placeholder app has no SSO method, so the launcher fails before the assignment check, and AADSTS50105 ("not assigned") couldn't be shown. A real app with OIDC/SAML would show that error.
- **Finding:** britt.green's sign-in was interrupted by a passkey registration prompt (Authenticator). The first attempt timed out; Cancel let her continue. This is probably the Microsoft-managed registration campaign. Review it with authentication methods in Week 5.
- **What I'd improve:** Configure SAML/OIDC SSO on a test app to capture AADSTS50105; name a business owner for the app (Week 4); add the app to the restricted group's access review.

## 2026-12-06: Campus administrative units, scoped helpdesk, restricted management AU (EV-021)
- **Problem:** Campus admins need to reset passwords for their own staff and students. A tenant-wide Helpdesk Administrator role would let them reset anyone in the district.
- **What we set:** Administrative units "Bluebonnet Middle School" and "Prairie Creek High School", each Dynamic User on `user.department`. Helpdesk Administrator assigned through PIM **scoped to the AU**: Sandra Delacroix → Bluebonnet (7 users), Gloria Templeton → High School (10 users). The Scope column shows the AU, not "Directory".
- **Why:** An AU is a boundary for *admin* rights, not for access to resources (that's what groups are for). The dynamic rule means a new hire or a campus transfer moves into the right AU with no ticket.
- **Risk found:** Lucia Ferraro is a High School teacher **and** a member of Finance & Grants - Restricted. Gloria's scoped role covered her, so Gloria could reset Lucia's password, sign in as her, and open the Grants Portal (CUI) without ever being approved for it. That breaks 3.1.1 and 3.1.5. CA006 (phishing-resistant MFA) is still report-only, so nothing would stop it.
- **Fix:** "Finance & Grants - Restricted Accounts", a **restricted management** AU (assigned membership) holding the same 4 people as the restricted group. Only admins scoped to *that* AU can manage its members. Tenant-wide admins and other AU scopes are blocked, even though Lucia stays in the High School AU.
- **Verification:** As britt.admin (Global Admin, nothing scoped to the restricted AU), Lucia's page shows a restricted management banner and Reset password is refused.
- **Portal notes:** AUs have no Validate Rules tab. Check the Users list after saving. The PIM assignment list can show "No results" until you click Refresh. Restricted management can only be turned on when the AU is created.
- **What I'd improve:** Convert campus assignments from Active/Permanent to Eligible with approval (Week 5 PIM). Name a scoped admin for the restricted AU (e.g. a Finance & Grants helpdesk role). Keep restricted AU membership in sync with the restricted group (access review, Week 4). Build a Mesquite Elementary AU.

## 2026-12-06: Mover test, Brent Holloway Bluebonnet → High School (EV-022)
- **Problem:** When staff change jobs or campuses, their old access tends to stay. That's privilege creep, the most common mover failure.
- **What we did:** Changed one HR attribute, Brent Holloway's **Department**, from Bluebonnet Middle School to `Prairie Creek High School`. No other admin action.
- **Result:** Within minutes he left the Bluebonnet AU and dynamic staff group and joined the High School AU and staff group. Scoped password-reset rights moved from Sandra to Gloria. He kept the Gradebook **Teacher** role (assigned to both campus staff groups) and his P2 license.
- **Finding:** The Week 1 **static** "Bluebonnet Middle School - Staff" group kept him, because static groups only change when a person changes them. It grants nothing today, but anything added to it later would reach someone who no longer works at that campus. Removed by hand.
- **Decision:** Kept the transfer (didn't revert) and updated the roster CSV so it still matches the tenant. Employee ID M1002 stays, as IDs normally do on transfer.
- **What I'd improve:** Retire the static campus groups and grant campus resources only to dynamic groups; until then, add "check static groups" to the mover checklist. Week 4 access reviews will catch anything missed.

## 2026-12-08: AI agent identities, day 1: inventory, blueprint lockdown, first blueprint (EV-023)
- **Problem:** AI agents are a new kind of identity. If anyone can create one, or nobody is accountable for it, agents become the next generation of orphaned service accounts, with access nobody reviews.
- **Inventory:** The Agent 365 registry listed **508 agents** (Microsoft agents such as Copilot and GitHub Copilot, plus third-party store agents), all **Available**, with 0 active users and 0 sessions. Entra showed **0 agent identities**. So none of those agents has its own identity: if one runs, it acts **on behalf of the signed-in user**, and the user Conditional Access policies (CA001, CA003, the restricted set) are what protect against it.
- **What we set:** "Users can register agent identity blueprints" **Yes → No** (User settings). Only Global Admins and the Agent ID Administrator/Developer roles can create blueprints now; a student can't create an agent with its own identity. Confirmed in the audit log ("Update authorization policy", 12/7 8:10 PM).
- **First blueprint:** "PCISD - Attendance Report Agent" (autonomous daily attendance summary), created with the admin center wizard. Owner = britt.admin (manages it). **Sole sponsor = Priya Nandakumar** (IT Staff, the accountable business person). No credentials. The agent identity has **no granted permissions**. The blueprint carries one permission Entra grants automatically ("Implicit"): Microsoft Graph `AgentIdentity.CreateAsManager`, so it can create and manage its *own* agent identities. With no credential on the blueprint, nothing can use it yet.
- **Finding:** The wizard silently added the creator as a **sponsor** on three separate objects: the blueprint, the blueprint principal, and the agent identity it auto-created. Removing it from one didn't remove it from the others. Lesson: check every object's owner/sponsor list, not just the one you created.
- **Why owner ≠ sponsor:** the owner can change the agent; the sponsor answers for it and is notified about its access and lifecycle. If the builder also sponsors their own agent, there's no independent accountability (separation of duties). Sponsors can disable or soft-delete the agent but can't change its settings or re-enable it. Automatic sponsor handover when a person leaves needs Lifecycle Workflows (Entra ID Governance), which this tenant doesn't have.
- **License reality:** Agent ID and blueprints work with P2 alone. Conditional Access for agents, agent access packages and custom agent lifecycle policies need **Agent 365** (with P1). Agent 365 is $15/user/month **billed yearly**, so it wasn't bought; those controls are designed but not built.
- **Gaps logged, not changed:** the built-in agent inactivity lifecycle policy is **Disabled**; third-party store agents are available to all users; Users can register applications = Yes; Users can create security groups = Yes; non-admins can create tenants; non-admins can browse the Entra admin center.
- **What I'd improve:** Allow only approved agents in the M365 agent settings; enable the inactivity lifecycle policy once its behavior is reviewed; with Agent 365, add a report-only CA policy blocking high-risk agent identities and an expiring access package for the agent; tighten the other default user permissions (Week 5 Secure Score).

## 2026-12-15: Business owners for groups and apps; orphaned objects (EV-025)
- **Problem:** Access reviews ask the *owner* "should these people still have access?" With no owner, nobody in the business answers for a group or app. That's an **orphaned** object.
- **Finding:** Three objects had no owner at all: Prairie Creek High School - Staff, PCISD Gradebook and Grants Portal.
- **What we set:** Campus admins own their campus staff group: Sandra Delacroix (Bluebonnet), Gloria Templeton (High School), Patricia Lindell (Mesquite). Each app has two business owners: Gradebook = Renee Calloway + Marcus Whitfield; Grants Portal = Victor Ambrose + Lorraine Medford. Two owners means no new orphan when one person leaves.
- **Decision: no admin accounts as app owners.** An app owner can add a new secret or certificate to the app and then sign in *as the app*. If an admin account owned every app, one stolen admin login would hand over every app identity too. This matters even more for AI agents, which are app-like identities.
- **Groups:** britt.admin stays an owner on all three campus groups for now (Bluebonnet and Mesquite already had it, the High School group was added to match). Logged as cleanup: replace it with a second campus owner.
- **Note on static groups:** Bluebonnet - Staff is a **static** group (members change only when a person changes them), so its new owner can now edit membership by hand. That's intended: she's accountable for the list. Dynamic groups still follow their rules.
- **Audit trail:** the log shows 4 successes and 4 failures for "Add owner to group". Each failure came seconds after a success, which fits a duplicate add of someone already listed. The log keeps failures too, which is what auditors want.
- **What I'd improve:** Replace admin group ownership with business owners; run a recurring "objects with fewer than 2 owners" report (part of capstone step 2).

## 2026-12-16: Access review of the restricted group; Lucia removed (EV-026)
- **Problem:** Lucia Ferraro, a high school teacher, had been in Finance & Grants - Restricted since Week 1. That gave her access to the Grants Portal (our CUI stand-in) with no business reason. Access like this only gets caught if someone is made to look.
- **What we set:** a one-time access review of the group: justification required, results applied by an admin (not automatically), and no response = no change. A real district would run this quarterly.
- **Reviewer choice:** Marcus Whitfield (District Admin), not the group owner. The only owner was britt.admin, and admins shouldn't certify business access. Members like Lorraine would be reviewing their own access. Marcus sits outside the group, so the strict restricted-group Conditional Access set doesn't apply to his sign-in.
- **Result:** Lucia denied; the 3 finance staff approved; results applied; group down to 3.
- **Recommendations are hints:** the review flagged all 4 people as "Deny, inactive user", because lab accounts never sign in. Accepting the recommendations would have locked out the whole finance team. A human decided based on job role and wrote down why.
- **Finding:** the review fixed the group but not the **restricted management AU**, which holds the same people through a separate hand-kept list. Lucia stayed there until removed by hand. Any control that copies a list by hand drifts out of sync.
- **What I'd improve:** make the restricted group's business owner (Lorraine) the reviewer, with a different approver for her own access; use dynamic AU membership or a scheduled sync check so the AU follows the group; run the review quarterly.

## 2026-12-17: PIM: Sandra's helpdesk role from standing to just-in-time (EV-027)
- **Problem:** Sandra held Helpdesk Administrator (scoped to Bluebonnet Middle) as a permanent Active assignment: admin powers 24/7, even when asleep or on vacation. If her password were phished, the attacker would get a helpdesk admin who can reset other people's passwords.
- **What we set (role settings, Helpdesk Administrator):** activation lasts at most 4 hours; needs MFA, a written reason and approval (approver: britt.admin); permanent Active assignments are no longer allowed. Sandra is now **Eligible**: she owns the role but has to ask to turn it on.
- **Test:** Sandra requested 1 hour with reason "Ticket #1042" → Pending approval → britt.admin approved → active 9:50 to 10:50 AM, then off on its own. PIM Resource audit shows every step with a name, time, reason and scope.
- **Finding:** changing the role settings did **not** change existing assignments. Gloria (High School) is still permanent Active. Policy changes don't clean up standing access; someone has to.
- **What I'd improve:** move Gloria to Eligible; make the two daily Global Admin accounts Eligible too (break-glass stays permanent); use an approver group that excludes the requester's own admin chain; require MFA on active assignment; apply the same settings to every privileged role, not just one.

## 2026-12-17: Deleted the user instead of the role assignment (EV-028)
- **What happened:** On 12/16 the step was "remove Sandra's Active assignment." britt.admin deleted **Sandra's user account** instead (2:41 PM). The Active tab no longer listed her, so it looked like success.
- **How it was found:** the next morning Sandra wasn't in All users. Deleted users showed only her; the audit log showed "Delete user" by britt.admin at 2:41:23 PM.
- **Recovery:** restored from Deleted users (soft-delete keeps users 30 days). Her Eligible assignment came back, and so did her **permanent Active admin role**. Her first activation then failed ("role assignment already exists") because she already had the role. The permanent assignment was removed by hand.
- **Lessons:** read the page title before clicking Delete (a user page deletes the person; the Assignments page deletes only the assignment). After any restore, re-check the account's roles, groups and AUs, because a restore brings back standing access too. The audit log turned a confusing problem into a clear timeline. This also covers the planned soft-delete/restore recovery test.
