[CmdletBinding()]
param([string[]]$domainNames)

Write-Output "Domain Name, MX Record"

$domainNames | foreach-object {
    $dn = $_
    $nsString = "nslookup -q=mx $_"
    write-verbose "Running Command: $nsString"

    $output = Invoke-Expression $nsString

    write-verbose "[Output] $output"

    $myMatches = $output -match "exchanger = (.+)$"

    $myMatches | foreach {
        Write-verbose "[myMatches] $_"
        $innerMatch = $_ -match "exchanger = (.+)$"
        if($innerMatch) {
            Write-Verbose "Inner Match Matches[1]: $($Matches[1])"
            Write-Output "$dn, $($Matches[1])"
        }
    }
} 

#example command line: .\mxrecordhunter.ps1 -domainnames "contoso.com","microsoft.com", "wingtailtoys.com" | out-file mxrecords.txt