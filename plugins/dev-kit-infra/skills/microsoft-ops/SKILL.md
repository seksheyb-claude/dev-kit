---
name: microsoft-ops
description: Use for Windows Server, Active Directory, DNS/DHCP, Group Policy, Microsoft 365 (Exchange Online, Teams, SharePoint, licensing), Microsoft Graph, or AD security review and hardening.
---

# Microsoft Ops

For script rules use `powershell-pro`.

## Rules

- Enumerate affected objects and export what you can (zone export, GPO backup) before changing anything. Run `-WhatIf`. Changes to AD, DNS, DHCP, GPO or tenant settings need the user's yes and a written rollback.
- Connect to Graph and Exchange Online with the narrowest scopes or app roles that do the job.
- In a security review, list each privileged group member with a justification, check delegation and ACLs, stale SPNs, unconstrained delegation and SYSVOL permissions, then rank fixes into quick wins and structural work. Write it to `docs/global/ops/security/`.

## Changes that break things

- **Kerberos RC4 (CVE-2026-20833):** since the April 2026 updates, domain controllers assume AES only for accounts without explicit `msDS-SupportedEncryptionTypes`; July 2026 removed the rollback. Service accounts with no AES keys and keytabs exported with RC4 keys only can fail. Check KDC events before blaming the application.
- **Windows Server 2025:** DES is removed and DCs do not issue RC4 ticket-granting tickets. Delegated managed service accounts enabled the "BadSuccessor" escalation (CVE-2025-53779): patch, and restrict who can create them or write their migration links.
- **NTLM:** Microsoft will disable it by default in the next major Windows Server release. Turn on NTLM auditing now.
- **Exchange Web Services (Exchange Online):** being disabled since October 2026, gone on 1 April 2027. Move to Graph.
- **SMTP AUTH Basic:** off by default for existing tenants from the end of January 2027 (admins can re-enable for now). Move senders to OAuth or another relay.
- **Modules:** `MSOnline` and `AzureAD` were retired in 2025; use Microsoft Graph or Entra PowerShell.
- **Support:** Windows Server 2016 extended support ends 12 January 2027.
