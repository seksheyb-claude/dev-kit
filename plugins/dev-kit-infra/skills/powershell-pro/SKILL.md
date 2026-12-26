---
name: powershell-pro
description: Use when the task involves PowerShell — Windows PowerShell 5.1 or PowerShell 7+ scripting, RSAT automation (Active Directory, DNS, DHCP, GPO), Azure/Az and Microsoft Graph automation, CI/CD scripting, module and manifest design, profile engineering, Pester testing, WinForms/WPF/MahApps.Metro or terminal (TUI) front-ends, PSRemoting/JEA, script signing, SecretManagement, and PowerShell security hardening.
---

# PowerShell Pro

The outcome is a script or tool that runs on the PowerShell the target really has, changes nothing by surprise and leaks no secret.

## Which PowerShell

Find the target version before writing: `$PSVersionTable`, `#Requires` lines, module manifests, the CI image.

- **Windows PowerShell 5.1** for hosts and modules that need .NET Framework. Use no 7-only syntax (ternary, `&&`/`||`, `??`, `?.`, `ForEach-Object -Parallel`).
- **PowerShell 7** for cross-platform, cloud, CI and containers. Target a supported LTS. Releases expire, so check the [support lifecycle](https://learn.microsoft.com/powershell/scripting/install/powershell-support-lifecycle) before naming one. At the end of 2026, 7.6 is the LTS and 7.4 and 7.5 are out of support.
- Mixed estates: detect the capability, or check the version, rather than assume.

## Changing a live system

- Query first with `Get-*` and list what will be affected.
- Back up what you can before changing it (DNS zone export, GPO backup) and say how to roll back.
- State-changing functions support `-WhatIf` and `-Confirm`; run `-WhatIf` before the real run. Changes to AD, DNS, DHCP, GPO or cloud resources need the user's yes.
- Before a cloud change, confirm the tenant and subscription in context.

## Credentials

No plaintext in scripts, logs, transcripts or output. Use SecretManagement, Key Vault, Managed Identity or DPAPI. Prefer JEA endpoints to broad remoting rights.

## Structure and front ends

Logic lives in modules (public and private functions, complete manifest, Pester tests on the public surface). Profiles import lazily. A UI only calls the module.

For a front end, use a TUI on servers and remote shells, WinForms for a small Windows utility, and WPF with external XAML (MahApps.Metro for tile dashboards) for a tool people will keep using. Long work never blocks the UI thread, and cancelling leaves nothing half-applied.
