[CmdletBinding()]
<#+
.SYNOPSIS
    Queries MX records for provided domain names and checks if the NameExchange matches *.mail.protection.outlook.com.
.DESCRIPTION
    This script takes one or more domain names, queries their MX records, and outputs a formatted table showing each domain, its MX record, and whether the MX record matches the Outlook protection pattern.
.PARAMETER domainNames
    An array of domain names to query for MX records.
.EXAMPLE
    .\Invoke-MxHunting.ps1 -domainNames "contoso.com","microsoft.com"
    .\Invoke-MxHunting.ps1 -domainNames "example.com" | Out-File mxresults.txt
.NOTES
    Author: David McWee
    Date: 2025-12-10
#>
param([string[]]$domainNames)

$results = @()

$domainNames | foreach-object {
    Resolve-DnsName -Name $_ -Type MX -ErrorAction SilentlyContinue | select-object Name,NameExchange | ForEach-Object {
        $Protection = "Other"
        Write-Debug "Checking if $($_.NameExchange) matches *.mail.protection.outlook.com"
        if ($($_.NameExchange) -like '*.mail.protection.outlook.*') {
            $Protection = "OutlookProtection"
        }
        elseif ($_.NameExchange -like '*.pphosted.*') {
            $Protection = "ProofPoint"
        }
        elseif($_.NameExchange -like '*.trendmicro.*') {
            $Protection = "TrendMicro"
        }

        $results += [PSCustomObject]@{
            Domain           = $_.Name
            NameExchange     = $_.NameExchange
            Protection       = $Protection
        }
    }
}

if ($results.Count -gt 0) {
    $results | Format-Table -AutoSize
}
