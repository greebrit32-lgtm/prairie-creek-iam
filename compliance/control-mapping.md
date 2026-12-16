# Control Mapping — NIST SP 800-171 Rev 2

> ⚠️ **Paraphrased, not official text.** Each requirement below is written in plain words for study.
> Before using any of this in an interview or portfolio, **check each row against the official
> NIST SP 800-171 Rev 2 PDF** (csrc.nist.gov). CMMC Level 2 assessors also test each requirement's
> assessment objectives in NIST SP 800-171A, so one requirement can need several pieces of evidence.

**How it's met:** `implemented` · `partial` · `inherited from Microsoft` · `not implemented` (→ add to `poam.md`)

## 3.1 Access Control

| Requirement | Requirement (paraphrased) | Lab feature | How it's met | Evidence ID |
|---|---|---|---|---|
| 3.1.1 | Only let authorized users, processes acting for them, and devices into the system | Named accounts only; Conditional Access (MFA for all, legacy auth blocked); apps require assignment (Gradebook, Grants Portal); break-glass accounts controlled | implemented | EV-001, EV-002, EV-004, EV-014, EV-017, EV-019, EV-020, EV-021, EV-022, EV-023 |
| 3.1.2 | Limit what each authorized user can do to the functions their job needs | Restricted group for grant data; app roles (Teacher/Student) assigned by group; Grants Portal assigned only to the restricted group | implemented (apps); partial (directory-wide) | EV-004, EV-006, EV-007, EV-019, EV-020 |
| 3.1.3 | Control where CUI flows, based on approved authorizations | Not yet addressed (CUI flow control is mostly data-layer: DLP, sensitivity labels) | not implemented | — |
| 3.1.4 | Separate duties so no single person can misuse access without being noticed | | | |
| 3.1.5 | Give least privilege, especially for security functions and privileged accounts | Separate admin/daily accounts; regular users hold no roles; dynamic groups give access by role; campus admins hold Helpdesk Administrator scoped to their campus administrative unit only; CUI-group accounts sit in a restricted management AU so no campus or tenant-wide admin can reset them. PIM (Week 5) planned: assignments are still Active/Permanent | partial | EV-001, EV-002, EV-003, EV-018, EV-019, EV-021, EV-022, EV-023 |
| 3.1.6 | Use non-privileged accounts for everyday, non-security work | `britt.admin` for admin work, `britt.green` (no roles) for daily work | partial (one admin so far) | EV-003 |
| 3.1.7 | Stop non-privileged users from running privileged functions, and log privileged actions | | | |
| 3.1.8 | Limit failed sign-in attempts | Smart lockout (10 attempts, 60 s) | implemented (inherited platform control, configured) | EV-013 |
| 3.1.9 | Show privacy and security notices that match CUI rules | | | |
| 3.1.10 | Lock sessions after inactivity and hide what was on screen | | | |
| 3.1.11 | End user sessions automatically after a defined condition | CA008: 4-hour sign-in frequency, no persistent browser for the restricted group | partial (restricted group only) | EV-016, EV-017 |
| 3.1.12 | Monitor and control remote access sessions | CA007 blocks sign-in outside the U.S. for the restricted group; sign-in logs reviewed | partial | EV-016, EV-017 |
| 3.1.13 | Use encryption to protect remote access sessions | Entra sign-in uses TLS | inherited from Microsoft | — |
| 3.1.14 | Route remote access through managed access control points | | | |
| 3.1.15 | Authorize remote use of privileged commands and remote access to security information | | | |
| 3.1.16 | Authorize wireless access before allowing connections | | | |
| 3.1.17 | Protect wireless access with authentication and encryption | | | |
| 3.1.18 | Control the connection of mobile devices | CA009 require compliant device: report-only (no Intune) | not implemented → POAM-001 | EV-016 |
| 3.1.19 | Encrypt CUI on mobile devices and mobile platforms | | | |
| 3.1.20 | Check and control connections to, and use of, external systems | | | |
| 3.1.21 | Limit use of portable storage devices on external systems | | | |
| 3.1.22 | Control CUI posted or processed on publicly accessible systems | | | |

## 3.5 Identification & Authentication

| Requirement | Requirement (paraphrased) | Lab feature | How it's met | Evidence ID |
|---|---|---|---|---|
| 3.5.1 | Identify users, processes acting for users, and devices | Every user has a unique UPN and employee ID from the HR roster | implemented | EV-002 |
| 3.5.2 | Verify (authenticate) those identities before allowing access | Password + MFA methods (Authenticator, passkeys, TAP); SSPR | implemented | EV-011, EV-012, EV-014 |
| 3.5.3 | Use MFA for privileged accounts (local and network) and for network access by non-privileged accounts | CA001 (admins) + CA003 (all users) require MFA; CA004 risk-based MFA | implemented | EV-011, EV-014, EV-015, EV-017 |
| 3.5.4 | Use replay-resistant authentication for network access to all accounts | Authenticator number matching; CA006 phishing-resistant MFA for restricted group (report-only until passkeys registered) | partial | EV-011, EV-016 |
| 3.5.5 | Don't reuse identifiers for a defined period | | | |
| 3.5.6 | Disable identifiers after a defined period of inactivity | | | |
| 3.5.7 | Enforce minimum password complexity and require characters to change when a new password is set | Entra password rules + custom banned list (district words) | partial (complexity is Microsoft-managed) | EV-013 |
| 3.5.8 | Block password reuse for a set number of generations | | | |
| 3.5.9 | Allow temporary passwords only for sign-in that must be changed right away to a permanent one | Bulk-created users must change their password at first sign-in; TAP is one-time, 1–8 h | implemented | EV-002, EV-011 |
| 3.5.10 | Store and transmit only cryptographically protected passwords | Entra stores and sends passwords only in protected form | inherited from Microsoft | EV-012 (note) |
| 3.5.11 | Hide (obscure) authentication information as it's typed | Sign-in pages mask passwords as typed | inherited from Microsoft | — |

_Skeleton created 2026-11-12. Filled from the evidence register through EV-020 (2026-12-05); blank rows are not yet addressed or out of scope for an identity lab. Completed in Week 5._
