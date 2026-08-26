# ==============================================================================
# SCRIPT DE TESTS DE SÉCURITÉ & DE VALIDATION DES SCÉNARIOS PAYGATE / VIP
# ==============================================================================

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$baseUrl = "http://localhost:5000"
$serverProcess = $null

Write-Host "====================================================" -ForegroundColor Cyan
Write-Host " LANCEMENT DE LA SUITE DE TESTS DE SECURITE PAYGATE " -ForegroundColor Cyan
Write-Host "====================================================" -ForegroundColor Cyan

# Verifier si le serveur tourne, sinon le demarrer temporairement
$isServerRunning = $false
try {
    $testPing = Invoke-WebRequest -Uri "$baseUrl/" -Method Get -TimeoutSec 2 -UseBasicParsing -ErrorAction Stop
    $isServerRunning = $true
    Write-Host " Serveur local deja actif sur $baseUrl" -ForegroundColor Green
} catch {
    Write-Host " Demarrage du serveur local pour les tests..." -ForegroundColor Yellow
    $serverScript = Join-Path $PSScriptRoot "server.ps1"
    $serverProcess = Start-Process powershell -ArgumentList "-ExecutionPolicy Bypass -File `"$serverScript`"" -PassThru -WindowStyle Hidden
    Start-Sleep -Seconds 3
}

$testResults = @()

function Assert-Test([string]$testName, [bool]$condition, [string]$details) {
    if ($condition) {
        Write-Host " [PASS] $testName" -ForegroundColor Green
        $global:testResults += [PSCustomObject]@{ Test = $testName; Status = "PASS"; Details = $details }
    } else {
        Write-Host " [FAIL] $testName - $details" -ForegroundColor Red
        $global:testResults += [PSCustomObject]@{ Test = $testName; Status = "FAIL"; Details = $details }
    }
}

try {
    # --------------------------------------------------------------------------
    # SCENARIO 1 : Paiement reussi (status = 0) -> VIP active
    # --------------------------------------------------------------------------
    $user1 = "test_user_success_" + (Get-Random)
    $init1 = Invoke-RestMethod -Uri "$baseUrl/api/paygate/initiate" -Method Post -Body (@{
        userId = $user1
        plan = "monthly"
        phoneNumber = "90123456"
        network = "TMONEY"
    } | ConvertTo-Json) -ContentType "application/json"

    $txId1 = $init1.identifier

    # Simulation callback reussi
    $cb1 = Invoke-RestMethod -Uri "$baseUrl/api/paygate/callback" -Method Post -Body (@{
        identifier = $txId1
        status = 0
        amount = 250
        payment_reference = "PAY_REF_OK_123"
    } | ConvertTo-Json) -ContentType "application/json"

    # Verifier statut utilisateur
    $status1 = Invoke-RestMethod -Uri "$baseUrl/api/subscription/status?userId=$user1" -Method Get

    Assert-Test "1. Paiement reussi -> VIP active" ($status1.isVip -eq $true -and $status1.subscription.plan -eq "monthly" -and $status1.subscription.active -eq $true) "VIP active: $($status1.isVip), Plan: $($status1.subscription.plan)"

    # --------------------------------------------------------------------------
    # SCENARIO 2 : Paiement echoue (status = 1) -> VIP non active
    # --------------------------------------------------------------------------
    $user2 = "test_user_failed_" + (Get-Random)
    $init2 = Invoke-RestMethod -Uri "$baseUrl/api/paygate/initiate" -Method Post -Body (@{
        userId = $user2
        plan = "monthly"
        phoneNumber = "90123456"
        network = "TMONEY"
    } | ConvertTo-Json) -ContentType "application/json"

    $txId2 = $init2.identifier

    $cb2 = Invoke-RestMethod -Uri "$baseUrl/api/paygate/callback" -Method Post -Body (@{
        identifier = $txId2
        status = 1
        amount = 250
    } | ConvertTo-Json) -ContentType "application/json"

    $status2 = Invoke-RestMethod -Uri "$baseUrl/api/subscription/status?userId=$user2" -Method Get
    Assert-Test "2. Paiement echoue -> VIP non active" ($status2.isVip -eq $false -and $status2.subscription -eq $null) "VIP active: $($status2.isVip)"

    # --------------------------------------------------------------------------
    # SCENARIO 3 : Paiement annule (status = 6) -> VIP non active
    # --------------------------------------------------------------------------
    $user3 = "test_user_cancel_" + (Get-Random)
    $init3 = Invoke-RestMethod -Uri "$baseUrl/api/paygate/initiate" -Method Post -Body (@{
        userId = $user3
        plan = "monthly"
        phoneNumber = "90123456"
        network = "TMONEY"
    } | ConvertTo-Json) -ContentType "application/json"

    $txId3 = $init3.identifier

    $cb3 = Invoke-RestMethod -Uri "$baseUrl/api/paygate/callback" -Method Post -Body (@{
        identifier = $txId3
        status = 6
        amount = 250
    } | ConvertTo-Json) -ContentType "application/json"

    $status3 = Invoke-RestMethod -Uri "$baseUrl/api/subscription/status?userId=$user3" -Method Get
    Assert-Test "3. Paiement annule -> VIP non active" ($status3.isVip -eq $false) "VIP active: $($status3.isVip)"

    # --------------------------------------------------------------------------
    # SCENARIO 4 : Paiement refuse / expire (status = 4) -> VIP non active
    # --------------------------------------------------------------------------
    $user4 = "test_user_expired_" + (Get-Random)
    $init4 = Invoke-RestMethod -Uri "$baseUrl/api/paygate/initiate" -Method Post -Body (@{
        userId = $user4
        plan = "yearly"
        phoneNumber = "90123456"
        network = "TMONEY"
    } | ConvertTo-Json) -ContentType "application/json"

    $txId4 = $init4.identifier

    $cb4 = Invoke-RestMethod -Uri "$baseUrl/api/paygate/callback" -Method Post -Body (@{
        identifier = $txId4
        status = 4
        amount = 2500
    } | ConvertTo-Json) -ContentType "application/json"

    $status4 = Invoke-RestMethod -Uri "$baseUrl/api/subscription/status?userId=$user4" -Method Get
    Assert-Test "4. Paiement refuse/expire -> VIP non active" ($status4.isVip -eq $false) "VIP active: $($status4.isVip)"

    # --------------------------------------------------------------------------
    # SCENARIO 5 : Paiement en attente (status = 2) -> VIP non active tant que non confirme
    # --------------------------------------------------------------------------
    $user5 = "test_user_pending_" + (Get-Random)
    $init5 = Invoke-RestMethod -Uri "$baseUrl/api/paygate/initiate" -Method Post -Body (@{
        userId = $user5
        plan = "weekly"
        phoneNumber = "90123456"
        network = "TMONEY"
    } | ConvertTo-Json) -ContentType "application/json"

    $txId5 = $init5.identifier

    $cb5 = Invoke-RestMethod -Uri "$baseUrl/api/paygate/callback" -Method Post -Body (@{
        identifier = $txId5
        status = 2
        amount = 100
    } | ConvertTo-Json) -ContentType "application/json"

    $status5 = Invoke-RestMethod -Uri "$baseUrl/api/subscription/status?userId=$user5" -Method Get
    Assert-Test "5. Paiement en attente -> VIP non active" ($status5.isVip -eq $false) "VIP active: $($status5.isVip)"

    # --------------------------------------------------------------------------
    # SCENARIO 6 : Callback invalide -> Rejete, VIP non active
    # --------------------------------------------------------------------------
    $cb6Failed = $false
    try {
        Invoke-RestMethod -Uri "$baseUrl/api/paygate/callback" -Method Post -Body (@{
            identifier = "INVALIDE_TX_9999"
            status = 0
            amount = 250
        } | ConvertTo-Json) -ContentType "application/json" -ErrorAction Stop
    } catch {
        $cb6Failed = $true
    }
    Assert-Test "6. Callback invalide (TX inexistante) -> Rejete (404/Error)" $cb6Failed "Callback rejete pour transaction non reconnue"

    # --------------------------------------------------------------------------
    # SCENARIO 7 : Callback envoye plusieurs fois -> Idempotence (une seule activation)
    # --------------------------------------------------------------------------
    $user7 = "test_user_idempotent_" + (Get-Random)
    $init7 = Invoke-RestMethod -Uri "$baseUrl/api/paygate/initiate" -Method Post -Body (@{
        userId = $user7
        plan = "monthly"
        phoneNumber = "90123456"
        network = "TMONEY"
    } | ConvertTo-Json) -ContentType "application/json"

    $txId7 = $init7.identifier

    # 1er callback
    $cb7_1 = Invoke-RestMethod -Uri "$baseUrl/api/paygate/callback" -Method Post -Body (@{
        identifier = $txId7
        status = 0
        amount = 250
        payment_reference = "PAY_REF_777"
    } | ConvertTo-Json) -ContentType "application/json"

    $expiry1 = $cb7_1.subscription.expiryDate

    # 2eme callback (duplicata)
    $cb7_2 = Invoke-RestMethod -Uri "$baseUrl/api/paygate/callback" -Method Post -Body (@{
        identifier = $txId7
        status = 0
        amount = 250
        payment_reference = "PAY_REF_777"
    } | ConvertTo-Json) -ContentType "application/json"

    # 3eme callback (duplicata)
    $cb7_3 = Invoke-RestMethod -Uri "$baseUrl/api/paygate/callback" -Method Post -Body (@{
        identifier = $txId7
        status = 0
        amount = 250
        payment_reference = "PAY_REF_777"
    } | ConvertTo-Json) -ContentType "application/json"

    $status7 = Invoke-RestMethod -Uri "$baseUrl/api/subscription/status?userId=$user7" -Method Get
    $expiryFinal = $status7.subscription.expiryDate

    Assert-Test "7. Idempotence callbacks multiples -> Pas de duplication de duree" ($cb7_2.idempotent -eq $true -and $expiry1 -eq $expiryFinal) "Idempotent: $($cb7_2.idempotent), Expiration inchangee: $expiryFinal"

    # --------------------------------------------------------------------------
    # SCENARIO 8 : Transaction d'un autre utilisateur -> Refusee
    # --------------------------------------------------------------------------
    $user8_owner = "user_owner_" + (Get-Random)
    $user8_attacker = "user_attacker_" + (Get-Random)

    $init8 = Invoke-RestMethod -Uri "$baseUrl/api/paygate/initiate" -Method Post -Body (@{
        userId = $user8_owner
        plan = "monthly"
        phoneNumber = "90123456"
        network = "TMONEY"
    } | ConvertTo-Json) -ContentType "application/json"

    $txId8 = $init8.identifier

    # Attaquant tente de verifier la transaction du proprietaire a son propre nom
    $stealAttemptFailed = $false
    try {
        Invoke-RestMethod -Uri "$baseUrl/api/paygate/verify" -Method Post -Body (@{
            identifier = $txId8
            userId = $user8_attacker
        } | ConvertTo-Json) -ContentType "application/json" -ErrorAction Stop
    } catch {
        $stealAttemptFailed = $true
    }

    $statusAttacker = Invoke-RestMethod -Uri "$baseUrl/api/subscription/status?userId=$user8_attacker" -Method Get
    Assert-Test "8. Transaction d'un autre utilisateur -> Rejetee (403)" ($stealAttemptFailed -and $statusAttacker.isVip -eq $false) "Attaquant non autorise"

    # --------------------------------------------------------------------------
    # SCENARIO 9 : Montant incorrect -> Rejete, VIP non active
    # --------------------------------------------------------------------------
    $user9 = "test_user_wrong_amount_" + (Get-Random)
    $init9 = Invoke-RestMethod -Uri "$baseUrl/api/paygate/initiate" -Method Post -Body (@{
        userId = $user9
        plan = "monthly" # Attendu : 250 FCFA
        phoneNumber = "90123456"
        network = "TMONEY"
    } | ConvertTo-Json) -ContentType "application/json"

    $txId9 = $init9.identifier

    # Callback avec montant frelaté (10 FCFA au lieu de 250)
    $wrongAmountRejected = $false
    try {
        Invoke-RestMethod -Uri "$baseUrl/api/paygate/callback" -Method Post -Body (@{
            identifier = $txId9
            status = 0
            amount = 10 # Faux montant !
        } | ConvertTo-Json) -ContentType "application/json" -ErrorAction Stop
    } catch {
        $wrongAmountRejected = $true
    }

    $status9 = Invoke-RestMethod -Uri "$baseUrl/api/subscription/status?userId=$user9" -Method Get
    Assert-Test "9. Montant incorrect -> Rejete (400), VIP non active" ($wrongAmountRejected -and $status9.isVip -eq $false) "Montant 10 F rejete au lieu de 250 F"

    # --------------------------------------------------------------------------
    # SCENARIO 10 : Transaction inexistante -> Rejetee, VIP non active
    # --------------------------------------------------------------------------
    $nonExistentRejected = $false
    try {
        Invoke-RestMethod -Uri "$baseUrl/api/paygate/verify" -Method Post -Body (@{
            identifier = "FAKE_TX_TOTALLY_INEXISTENT"
            userId = "someone"
        } | ConvertTo-Json) -ContentType "application/json" -ErrorAction Stop
    } catch {
        $nonExistentRejected = $true
    }
    Assert-Test "10. Transaction inexistante -> Rejetee (404)" $nonExistentRejected "Transaction non trouvee"

    # --------------------------------------------------------------------------
    # SCENARIO 11 : Abonnement expire -> VIP desactive automatiquement
    # --------------------------------------------------------------------------
    $user11 = "test_user_expired_auto_" + (Get-Random)
    # Creer d'abord un abonnement valide
    $init11 = Invoke-RestMethod -Uri "$baseUrl/api/paygate/initiate" -Method Post -Body (@{
        userId = $user11
        plan = "weekly"
        phoneNumber = "90123456"
        network = "TMONEY"
    } | ConvertTo-Json) -ContentType "application/json"
    $txId11 = $init11.identifier
    $cb11 = Invoke-RestMethod -Uri "$baseUrl/api/paygate/callback" -Method Post -Body (@{
        identifier = $txId11
        status = 0
        amount = 100
    } | ConvertTo-Json) -ContentType "application/json"

    # Forcer la date d'expiration dans le passe directement dans la base subscriptions
    $subFile = Join-Path $PSScriptRoot "data\subscriptions.json"
    $subsData = Get-Content $subFile -Raw | ConvertFrom-Json
    if ($subsData.PSObject.Properties[$user11]) {
        $subsData.$user11.expiryDate = (Get-Date).AddDays(-2).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
        $subsData | ConvertTo-Json -Depth 10 | Set-Content $subFile -Encoding UTF8
    }

    # Interroger le serveur
    $status11 = Invoke-RestMethod -Uri "$baseUrl/api/subscription/status?userId=$user11" -Method Get
    Assert-Test "11. Abonnement expire -> VIP desactive automatiquement" ($status11.isVip -eq $false) "Statut renvoye: isVip = $($status11.isVip)"

    # --------------------------------------------------------------------------
    # SCENARIO 12 : Tentative d'activation directe depuis le frontend / faux parametres -> Rejetee
    # --------------------------------------------------------------------------
    $user12 = "test_user_fake_param_" + (Get-Random)
    # L'utilisateur appelle verify avec un faux identifier sans passage serveur
    $fakeParamRejected = $false
    try {
        Invoke-RestMethod -Uri "$baseUrl/api/paygate/verify" -Method Post -Body (@{
            identifier = "JEU_FAKE_PARAM_12345"
            userId = $user12
        } | ConvertTo-Json) -ContentType "application/json" -ErrorAction Stop
    } catch {
        $fakeParamRejected = $true
    }
    $status12 = Invoke-RestMethod -Uri "$baseUrl/api/subscription/status?userId=$user12" -Method Get
    Assert-Test "12. Tentative de faux parametres frontend -> Rejetee, VIP non active" ($fakeParamRejected -and $status12.isVip -eq $false) "Faux identifier neutralise"

} finally {
    if ($serverProcess) {
        Stop-Process -Id $serverProcess.Id -Force -ErrorAction SilentlyContinue
    }
}

Write-Host "====================================================" -ForegroundColor Cyan
Write-Host " RESUME DES TESTS : " -ForegroundColor Cyan
$passCount = ($testResults | Where-Object { $_.Status -eq "PASS" }).Count
$totalCount = $testResults.Count
Write-Host " $passCount / $totalCount tests reussis avec succes." -ForegroundColor $(if ($passCount -eq $totalCount) { "Green" } else { "Red" })
Write-Host "====================================================" -ForegroundColor Cyan
