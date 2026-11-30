# Plan of Action & Milestones (POA&M)

A POA&M lists each requirement that isn't fully met, the risk, and the plan and date to fix it.
In CMMC Level 2, only some requirements may be on a POA&M at certification, and items must be closed
within a set time. Check current CMMC program rules before relying on specifics.

| POA&M ID | Requirement | Gap (what's missing) | Risk (L/M/H) | Planned fix | Milestone date | Status |
|---|---|---|---|---|---|---|
| POAM-001 | 3.1.18 (control connection of mobile devices); supports 3.1.1 | Restricted group (CUI stand-in) can sign in from any device. CA009 (require compliant device) runs Report-only because the lab has no Intune, so no device can be marked compliant. | M: offset by phishing-resistant MFA (CA006), US-only access (CA007), 4-hour non-persistent sessions (CA008) | Enroll Finance & Grants devices in Intune with a compliance policy (encryption, OS version, screen lock); confirm CA009 report-only results show success; switch CA009 On. Evidence: EV-016. | Outside lab scope (needs Intune licensing); re-evaluate at lab close 2026-12-22 | Open |

## Candidate gaps to evaluate (fill in during Weeks 2–5)
- Require compliant device: Conditional Access policy runs report-only (no Intune).
- Break-glass accounts use Authenticator on one phone; plan is separate passkeys per account.
- Personal Microsoft account (`#EXT#`) holds standing Global Administrator.

_Completed in Week 5._
