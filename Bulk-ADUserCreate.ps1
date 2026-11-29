param (
    [string]$CsvPath = "C:\IT-Automation\new_hires.csv",
    [string]$Domain = "husmek.local"
)

Import-Module ActiveDirectory
$Users = Import-Csv -Path $CsvPath -Encoding UTF8
$DefaultPassword = ConvertTo-SecureString "Husmek2026!Pass" -AsPlainText -Force

foreach ($User in $Users) {
    $Sam = $User.SamAccountName
    $FullName = "$($User.FirstName) $($User.LastName)"
    $TargetOU = "OU=$($User.Department),DC=husmek,DC=local"

    if (Get-ADUser -Filter "SamAccountName -eq '$Sam'" -ErrorAction SilentlyContinue) {
        Write-Warning "[ATLANDI] Kullanici zaten mevcut: $Sam"
        continue
    }

    New-ADUser -Name $FullName `
               -GivenName $User.FirstName `
               -Surname $User.LastName `
               -SamAccountName $Sam `
               -UserPrincipalName "$Sam@$Domain" `
               -Title $User.Title `
               -Department $User.Department `
               -Path $TargetOU `
               -AccountPassword $DefaultPassword `
               -ChangePasswordAtLogon $true `
               -Enabled $true

    Write-Host "[BASARILI] Kullanici olusturuldu: $FullName ($TargetOU)" -ForegroundColor Green

    if ($User.Department -eq "Finance") {
        Add-ADGroupMember -Identity "GRP-Finance" -Members $Sam
        Write-Host "   -> GRP-Finance grubuna eklendi." -ForegroundColor Cyan
    }
}
