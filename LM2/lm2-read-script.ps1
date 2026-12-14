#Setting up our functions
$pets = Import-Csv -Path "C:\powershell-intermediate-isaac\LM2\pets.csv"
$exportpath = "C:\powershell-intermediate-isaac\LM2\pets.json"

#Getting our CSV file and converting it to JSON
$pets | ConvertTo-Json | Out-File -FilePath $exportpath