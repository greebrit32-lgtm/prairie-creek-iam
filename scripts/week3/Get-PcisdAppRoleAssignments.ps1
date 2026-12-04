<#
.SYNOPSIS
    READ-ONLY. Lists who is assigned to an enterprise app and which app role each one has.
.DESCRIPTION
    Week 3, Step 2 (EV-019). Confirms group-based app role assignments for "PCISD Gradebook"
    and whether "Assignment required" is on. Changes nothing in the tenant.
    Scope: Application.Read.All (least privilege for reading service principals and assignments).
.EXAMPLE
    ./Get-PcisdAppRoleAssignments.ps1 -AppName "PCISD Gradebook"
#>
param([string]$AppName = "PCISD Gradebook")

Connect-MgGraph -Scopes "Application.Read.All" -NoWelcome
$ctx = Get-MgContext
if ($ctx.Account -notlike "britt.admin@*") { Disconnect-MgGraph | Out-Null; throw "Signed in as the wrong account. Use britt.admin." }
Write-Host "Signed in as britt.admin (scopes: $($ctx.Scopes -join ', '))"

# The enterprise app (service principal) holds the assignments; the app registration holds the role definitions.
$sp = Get-MgServicePrincipal -Filter "displayName eq '$AppName'"
if (-not $sp) { throw "No enterprise app named '$AppName'." }

# Map each role's ID to its name. An all-zero ID means "Default Access" (no role chosen).
$roleNames = @{}
foreach ($r in $sp.AppRoles) { $roleNames[[string]$r.Id] = $r.DisplayName }

Write-Host "`nApp: $($sp.DisplayName)   Assignment required: $($sp.AppRoleAssignmentRequired)"
Get-MgServicePrincipalAppRoleAssignedTo -ServicePrincipalId $sp.Id -All |
    Select-Object PrincipalDisplayName, PrincipalType,
        @{ n = 'Role'; e = { if ($_.AppRoleId -eq [guid]::Empty) { 'Default Access' } else { $roleNames[[string]$_.AppRoleId] } } },
        @{ n = 'AssignedUtc'; e = { $_.CreatedDateTime.ToString('yyyy-MM-dd HH:mm') } } |
    Sort-Object PrincipalDisplayName | Format-Table -AutoSize | Out-String -Width 200

Disconnect-MgGraph | Out-Null
