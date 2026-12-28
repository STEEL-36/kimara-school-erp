#Requires -Version 5.1
# Alias: full demo/mock/seed purge (accounts + tenants + business fixtures).
& (Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) 'remove-demo-data.ps1')
