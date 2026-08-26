# ==============================================================================
# SERVEUR LOCAL SECURISE POUR LE JEU INTIMITE & DEFI (PAYGATE GLOBAL & ABONNEMENTS)
# ==============================================================================

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$port = 5000
$folder = $PSScriptRoot
if (-not $folder) { $folder = Get-Location }

# Repertoire de donnees persistantes pour transactions et abonnements
$dataDir = Join-Path $folder "data"
if (-not (Test-Path $dataDir)) {
    New-Item -ItemType Directory -Path $dataDir -Force | Out-Null
}

$transactionsFile = Join-Path $dataDir "transactions.json"
$subscriptionsFile = Join-Path $dataDir "subscriptions.json"

if (-not (Test-Path $transactionsFile)) {
    "{}" | Out-File -FilePath $transactionsFile -Encoding utf8
}
if (-not (Test-Path $subscriptionsFile)) {
    "{}" | Out-File -FilePath $subscriptionsFile -Encoding utf8
}

# Configuration PayGateGlobal
$PAYGATE_CONFIG = @{
    AuthToken     = "4e037c68-bc95-46a7-bde1-214f1c2e2d32"
    ApiPayUrl     = "https://paygateglobal.com/api/v1/pay"
    ApiStatusUrl  = "https://paygateglobal.com/api/v2/status"
    Plans         = @{
        "weekly"  = @{ name = "Hebdomadaire"; amount = 100; days = 7; label = "100 F / semaine" }
        "monthly" = @{ name = "Mensuel"; amount = 250; days = 30; label = "250 F / mois" }
        "yearly"  = @{ name = "Annuel"; amount = 2500; days = 365; label = "2 500 F / an" }
    }
}

# Fonctions d'acces securise aux donnees
$fileLock = New-Object Object

function Get-DbTransactions {
    [System.Threading.Monitor]::Enter($fileLock)
    try {
        if (Test-Path $transactionsFile) {
            $content = Get-Content -Path $transactionsFile -Raw -Encoding UTF8
            if ($content -and $content.Trim()) {
                return ($content | ConvertFrom-Json)
            }
        }
    } catch {}
    finally {
        [System.Threading.Monitor]::Exit($fileLock)
    }
    return [PSCustomObject]@{}
}

function Save-DbTransactions($data) {
    [System.Threading.Monitor]::Enter($fileLock)
    try {
        $json = $data | ConvertTo-Json -Depth 10
        [System.IO.File]::WriteAllText($transactionsFile, $json, [System.Text.Encoding]::UTF8)
    } finally {
        [System.Threading.Monitor]::Exit($fileLock)
    }
}

function Get-DbSubscriptions {
    [System.Threading.Monitor]::Enter($fileLock)
    try {
        if (Test-Path $subscriptionsFile) {
            $content = Get-Content -Path $subscriptionsFile -Raw -Encoding UTF8
            if ($content -and $content.Trim()) {
                return ($content | ConvertFrom-Json)
            }
        }
    } catch {}
    finally {
        [System.Threading.Monitor]::Exit($fileLock)
    }
    return [PSCustomObject]@{}
}

function Save-DbSubscriptions($data) {
    [System.Threading.Monitor]::Enter($fileLock)
    try {
        $json = $data | ConvertTo-Json -Depth 10
        [System.IO.File]::WriteAllText($subscriptionsFile, $json, [System.Text.Encoding]::UTF8)
    } finally {
        [System.Threading.Monitor]::Exit($fileLock)
    }
}

function Send-JsonResponse($response, $data, [int]$statusCode = 200) {
    $json = $data | ConvertTo-Json -Depth 10 -Compress
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($json)
    $response.ContentType = "application/json; charset=utf-8"
    $response.StatusCode = $statusCode
    $response.ContentLength64 = $bytes.Length
    $response.OutputStream.Write($bytes, 0, $bytes.Length)
    $response.OutputStream.Close()
}

$listener = New-Object System.Net.HttpListener
$url = "http://localhost:$port/"
$listener.Prefixes.Add($url)

try {
    $listener.Start()
    Write-Host "====================================================" -ForegroundColor Magenta
    Write-Host " SERVEUR LOCAL SECURISE ACTIF : $url" -ForegroundColor Green
    Write-Host " Gestionnaire PayGate & Abonnements VIP pret !" -ForegroundColor Cyan
    Write-Host "====================================================" -ForegroundColor Magenta
    Start-Process $url

    while ($listener.IsListening) {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response

        # CORS Headers
        $response.AddHeader("Access-Control-Allow-Origin", "*")
        $response.AddHeader("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        $response.AddHeader("Access-Control-Allow-Headers", "Content-Type, Accept, Authorization")

        if ($request.HttpMethod -eq "OPTIONS") {
            $response.StatusCode = 200
            $response.OutputStream.Close()
            continue
        }

        $rawPath = $request.Url.AbsolutePath.Trim('/')

        # --------------------------------------------------------------------------
        # 1. API: INITIATION D'UN PAIEMENT PAYGATE
        # POST /api/paygate/initiate
        # --------------------------------------------------------------------------
        if ($rawPath -eq "api/paygate/initiate" -and $request.HttpMethod -eq "POST") {
            try {
                $reader = New-Object System.IO.StreamReader($request.InputStream, [System.Text.Encoding]::UTF8)
                $bodyStr = $reader.ReadToEnd()
                $body = $bodyStr | ConvertFrom-Json

                $userId = if ($body.userId) { [string]$body.userId } else { "anonymous_" + (Get-Date -Format "yyyyMMddHHmmss") }
                $planKey = if ($body.plan -and $PAYGATE_CONFIG.Plans.ContainsKey($body.plan)) { [string]$body.plan } else { "monthly" }
                $plan = $PAYGATE_CONFIG.Plans[$planKey]
                $phone = if ($body.phoneNumber) { ([string]$body.phoneNumber -replace '[^0-9]', '') } else { "" }
                $network = if ($body.network -and ($body.network -eq "FLOOZ" -or $body.network -eq "TMONEY")) { [string]$body.network } else { "TMONEY" }
                
                # Generation d'un identifiant de transaction unique
                $identifier = "JEU_" + (Get-Date -Format "yyyyMMddHHmmss") + "_" + (Get-Random -Minimum 1000 -Maximum 9999)

                # Enregistrement en base de donnees de la transaction a l'etat "pending"
                $allTxs = Get-DbTransactions
                $newTx = [PSCustomObject]@{
                    identifier       = $identifier
                    userId           = $userId
                    plan             = $planKey
                    planName         = $plan.name
                    amount           = [int]$plan.amount
                    currency         = "XOF"
                    days             = [int]$plan.days
                    phoneNumber      = $phone
                    network          = $network
                    status           = "pending"
                    createdAt        = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
                    updatedAt        = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
                    txReference      = $null
                    paymentReference = $null
                    completedAt      = $null
                }

                $allTxs | Add-Member -NotePropertyName $identifier -NotePropertyValue $newTx -Force
                Save-DbTransactions $allTxs

                # Appel reel a PayGate Global API v1 si un numero est fourni
                if ($phone.Length -ge 8) {
                    $payPayload = @{
                        auth_token   = $PAYGATE_CONFIG.AuthToken
                        phone_number = $phone
                        amount       = $plan.amount
                        description  = "Abonnement $($plan.name) - Intimite et Defi"
                        identifier   = $identifier
                        network      = $network
                    } | ConvertTo-Json -Compress

                    try {
                        $paygateResp = Invoke-RestMethod -Uri $PAYGATE_CONFIG.ApiPayUrl -Method Post -Body $payPayload -ContentType "application/json"
                        if ($paygateResp.tx_reference) {
                            $newTx.txReference = [string]$paygateResp.tx_reference
                            Save-DbTransactions $allTxs
                        }
                    } catch {
                        Write-Host "Info: PayGate direct en attente : $($_.Exception.Message)" -ForegroundColor DarkYellow
                    }
                }

                Send-JsonResponse $response @{
                    status       = 0
                    success      = $true
                    identifier   = $identifier
                    tx_reference = $newTx.txReference
                    plan         = $planKey
                    amount       = $plan.amount
                    message      = "Transaction initiee avec succes"
                }
            } catch {
                Send-JsonResponse $response @{ status = 1; success = $false; message = $_.Exception.Message } 500
            }
            continue
        }

        # --------------------------------------------------------------------------
        # 2. API: CALLBACK / WEBHOOK PAYGATE
        # POST ou GET /api/paygate/callback
        # --------------------------------------------------------------------------
        if ($rawPath -eq "api/paygate/callback") {
            try {
                $params = @{}
                
                # Extraction des parametres GET
                if ($request.QueryString.Count -gt 0) {
                    foreach ($key in $request.QueryString.AllKeys) {
                        if ($key) { $params[$key] = $request.QueryString[$key] }
                    }
                }

                # Extraction des parametres POST si present
                if ($request.HttpMethod -eq "POST") {
                    $reader = New-Object System.IO.StreamReader($request.InputStream, [System.Text.Encoding]::UTF8)
                    $bodyStr = $reader.ReadToEnd()
                    if ($bodyStr -and $bodyStr.Trim()) {
                        try {
                            $jsonBody = $bodyStr | ConvertFrom-Json
                            foreach ($prop in $jsonBody.PSObject.Properties) {
                                $params[$prop.Name] = $prop.Value
                            }
                        } catch {
                            # Cas form-urlencoded
                            $bodyParts = $bodyStr.Split('&')
                            foreach ($part in $bodyParts) {
                                $kv = $part.Split('=')
                                if ($kv.Length -eq 2) {
                                    $params[[System.Uri]::UnescapeDataString($kv[0])] = [System.Uri]::UnescapeDataString($kv[1])
                                }
                            }
                        }
                    }
                }

                $identifier = if ($params["identifier"]) { [string]$params["identifier"] } else { "" }
                $txRef = if ($params["tx_reference"]) { [string]$params["tx_reference"] } else { "" }
                $paymentRef = if ($params["payment_reference"]) { [string]$params["payment_reference"] } else { "" }
                $callbackStatus = if ($params.ContainsKey("status")) { [string]$params["status"] } else { "" }
                $reportedAmount = if ($params["amount"]) { [int]$params["amount"] } else { 0 }

                # Retrouver la transaction
                $allTxs = Get-DbTransactions
                $targetTx = $null
                $txKeyFound = $null

                if ($identifier -and $allTxs.PSObject.Properties[$identifier]) {
                    $targetTx = $allTxs.$identifier
                    $txKeyFound = $identifier
                } elseif ($txRef) {
                    foreach ($prop in $allTxs.PSObject.Properties) {
                        if ($prop.Value.txReference -eq $txRef) {
                            $targetTx = $prop.Value
                            $txKeyFound = $prop.Name
                            break
                        }
                    }
                }

                if (-not $targetTx) {
                    Send-JsonResponse $response @{
                        status  = 1
                        success = $false
                        message = "Transaction introuvable dans la base de donnees"
                    } 404
                    continue
                }

                # IDEMPOTENCE : Si la transaction est deja marquee "completed", ne pas re-creer ou prolonger en double
                if ($targetTx.status -eq "completed") {
                    $allSubs = Get-DbSubscriptions
                    $existingSub = if ($allSubs.PSObject.Properties[$targetTx.userId]) { $allSubs.$($targetTx.userId) } else { $null }
                    Send-JsonResponse $response @{
                        status       = 0
                        success      = $true
                        idempotent   = $true
                        isVip        = $true
                        message      = "Transaction deja validee (traitement idempotent)"
                        identifier   = $targetTx.identifier
                        subscription = $existingSub
                    } 200
                    continue
                }

                # Verification du montant
                if ($reportedAmount -gt 0 -and $reportedAmount -ne $targetTx.amount) {
                    $targetTx.status = "amount_mismatch"
                    $targetTx.updatedAt = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
                    Save-DbTransactions $allTxs
                    Send-JsonResponse $response @{
                        status  = 1
                        success = $false
                        message = "Le montant recu ($reportedAmount) ne correspond pas au montant attendu ($($targetTx.amount))"
                    } 400
                    continue
                }

                # Verification aupres de l'API PayGate Status v2
                $isConfirmedSuccess = $false
                if ($callbackStatus -eq "0" -or $callbackStatus -eq "success") {
                    $isConfirmedSuccess = $true
                }

                try {
                    $statusPayload = @{
                        auth_token = $PAYGATE_CONFIG.AuthToken
                        identifier = $targetTx.identifier
                    } | ConvertTo-Json -Compress

                    $paygateStatus = Invoke-RestMethod -Uri $PAYGATE_CONFIG.ApiStatusUrl -Method Post -Body $statusPayload -ContentType "application/json"
                    if ($paygateStatus) {
                        if ($paygateStatus.PSObject.Properties["status"] -and [int]$paygateStatus.status -eq 0) {
                            $isConfirmedSuccess = $true
                            if ($paygateStatus.payment_reference) {
                                $paymentRef = [string]$paygateStatus.payment_reference
                            }
                        } elseif ($paygateStatus.PSObject.Properties["status"] -and ([int]$paygateStatus.status -eq 4 -or [int]$paygateStatus.status -eq 6)) {
                            $isConfirmedSuccess = $false
                        }
                    }
                } catch {
                    # Si PayGate direct injoignable
                }

                if ($isConfirmedSuccess) {
                    # Validation et activation de l'abonnement
                    $now = Get-Date
                    $nowIso = $now.ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
                    $expiry = $now.AddDays($targetTx.days)
                    $expiryIso = $expiry.ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")

                    $targetTx.status = "completed"
                    $targetTx.paymentReference = $paymentRef
                    $targetTx.completedAt = $nowIso
                    $targetTx.updatedAt = $nowIso
                    Save-DbTransactions $allTxs

                    # Enregistrement / prolongation de l'abonnement VIP utilisateur
                    $allSubs = Get-DbSubscriptions
                    $userId = [string]$targetTx.userId
                    
                    # Si l'utilisateur a deja un abonnement actif en cours, prolonger a partir de la date d'expiration restante
                    if ($allSubs.PSObject.Properties[$userId] -and $allSubs.$userId.active -eq $true) {
                        $currentExp = [DateTime]::Parse($allSubs.$userId.expiryDate)
                        if ($currentExp -gt $now) {
                            $expiry = $currentExp.AddDays($targetTx.days)
                            $expiryIso = $expiry.ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
                        }
                    }

                    $subRecord = [PSCustomObject]@{
                        userId           = $userId
                        active           = $true
                        plan             = $targetTx.plan
                        planName         = $targetTx.planName
                        amount           = $targetTx.amount
                        currency         = $targetTx.currency
                        startDate        = $nowIso
                        expiryDate       = $expiryIso
                        lastTxIdentifier = $targetTx.identifier
                        paymentReference = $paymentRef
                        updatedAt        = $nowIso
                    }

                    $allSubs | Add-Member -NotePropertyName $userId -NotePropertyValue $subRecord -Force
                    Save-DbSubscriptions $allSubs

                    Send-JsonResponse $response @{
                        status       = 0
                        success      = $true
                        isVip        = $true
                        message      = "Paiement valide avec succes et statut VIP active"
                        subscription = $subRecord
                    } 200
                } else {
                    # Le statut PayGate n'est pas 0 (ex: 2 = pending, 4 = expired, 6 = cancelled)
                    $txStatus = switch ($callbackStatus) {
                        "2" { "pending" }
                        "4" { "expired" }
                        "6" { "cancelled" }
                        default { "failed" }
                    }
                    $targetTx.status = $txStatus
                    $targetTx.updatedAt = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
                    Save-DbTransactions $allTxs

                    Send-JsonResponse $response @{
                        status  = 1
                        success = $false
                        isVip   = $false
                        message = "Paiement non confirme (statut: $txStatus). Aucun acces VIP accorde."
                    } 200
                }
            } catch {
                Send-JsonResponse $response @{ status = 1; success = $false; message = $_.Exception.Message } 500
            }
            continue
        }

        # --------------------------------------------------------------------------
        # 3. API: VERIFICATION SERVEUR D'UNE TRANSACTION
        # POST /api/paygate/verify
        # --------------------------------------------------------------------------
        if ($rawPath -eq "api/paygate/verify" -and $request.HttpMethod -eq "POST") {
            try {
                $reader = New-Object System.IO.StreamReader($request.InputStream, [System.Text.Encoding]::UTF8)
                $bodyStr = $reader.ReadToEnd()
                $body = $bodyStr | ConvertFrom-Json

                $identifier = if ($body.identifier) { [string]$body.identifier } else { "" }
                $userId = if ($body.userId) { [string]$body.userId } else { "" }

                if (-not $identifier) {
                    Send-JsonResponse $response @{ status = 1; success = $false; isVip = $false; message = "Identifiant de transaction requis" } 400
                    continue
                }

                $allTxs = Get-DbTransactions
                if (-not $allTxs.PSObject.Properties[$identifier]) {
                    Send-JsonResponse $response @{ status = 1; success = $false; isVip = $false; message = "Transaction introuvable" } 404
                    continue
                }

                $targetTx = $allTxs.$identifier

                # Verification de l'utilisateur
                if ($userId -and $targetTx.userId -and $targetTx.userId -ne $userId -and -not $targetTx.userId.StartsWith("anonymous_")) {
                    Send-JsonResponse $response @{ status = 1; success = $false; isVip = $false; message = "Cette transaction appartient a un autre utilisateur" } 403
                    continue
                }

                # Si deja completed, retourner les donnees d'abonnement
                if ($targetTx.status -eq "completed") {
                    $allSubs = Get-DbSubscriptions
                    $sub = if ($allSubs.PSObject.Properties[$targetTx.userId]) { $allSubs.$($targetTx.userId) } else { $null }
                    Send-JsonResponse $response @{
                        status       = 0
                        success      = $true
                        isVip        = $true
                        subscription = $sub
                        message      = "Abonnement VIP actif et confirme"
                    }
                    continue
                }

                # Contre-verification aupres de PayGate Status v2
                $isSuccess = $false
                $paymentRef = ""
                try {
                    $statusPayload = @{
                        auth_token = $PAYGATE_CONFIG.AuthToken
                        identifier = $targetTx.identifier
                    } | ConvertTo-Json -Compress

                    $statusRes = Invoke-RestMethod -Uri $PAYGATE_CONFIG.ApiStatusUrl -Method Post -Body $statusPayload -ContentType "application/json"
                    if ($statusRes -and $statusRes.status -eq 0) {
                        $isSuccess = $true
                        $paymentRef = [string]$statusRes.payment_reference
                    } elseif ($statusRes -and $statusRes.status -eq 2) {
                        Send-JsonResponse $response @{
                            status  = 2
                            success = $false
                            isVip   = $false
                            message = "Paiement en cours de validation sur votre telephone"
                        }
                        continue
                    }
                } catch {
                    Write-Host "Verification PayGate v2..." -ForegroundColor DarkGray
                }

                if ($isSuccess) {
                    $now = Get-Date
                    $nowIso = $now.ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
                    $expiry = $now.AddDays($targetTx.days)
                    $expiryIso = $expiry.ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")

                    $targetTx.status = "completed"
                    $targetTx.paymentReference = $paymentRef
                    $targetTx.completedAt = $nowIso
                    $targetTx.updatedAt = $nowIso
                    Save-DbTransactions $allTxs

                    $allSubs = Get-DbSubscriptions
                    $uId = [string]$targetTx.userId
                    $subRecord = [PSCustomObject]@{
                        userId           = $uId
                        active           = $true
                        plan             = $targetTx.plan
                        planName         = $targetTx.planName
                        amount           = $targetTx.amount
                        currency         = $targetTx.currency
                        startDate        = $nowIso
                        expiryDate       = $expiryIso
                        lastTxIdentifier = $targetTx.identifier
                        paymentReference = $paymentRef
                        updatedAt        = $nowIso
                    }
                    $allSubs | Add-Member -NotePropertyName $uId -NotePropertyValue $subRecord -Force
                    Save-DbSubscriptions $allSubs

                    Send-JsonResponse $response @{
                        status       = 0
                        success      = $true
                        isVip        = $true
                        subscription = $subRecord
                        message      = "Paiement confirme par PayGate !"
                    }
                } else {
                    Send-JsonResponse $response @{
                        status  = 1
                        success = $false
                        isVip   = $false
                        message = "Paiement non confirme aupres de PayGate"
                    }
                }
            } catch {
                Send-JsonResponse $response @{ status = 1; success = $false; isVip = $false; message = $_.Exception.Message } 500
            }
            continue
        }

        # --------------------------------------------------------------------------
        # 4. API: STATUT DE L'ABONNEMENT UTILISATEUR
        # GET ou POST /api/subscription/status
        # --------------------------------------------------------------------------
        if ($rawPath -eq "api/subscription/status") {
            try {
                $userId = ""
                if ($request.HttpMethod -eq "POST") {
                    $reader = New-Object System.IO.StreamReader($request.InputStream, [System.Text.Encoding]::UTF8)
                    $bodyStr = $reader.ReadToEnd()
                    if ($bodyStr) {
                        $body = $bodyStr | ConvertFrom-Json
                        $userId = if ($body.userId) { [string]$body.userId } else { "" }
                    }
                } else {
                    $userId = if ($request.QueryString["userId"]) { [string]$request.QueryString["userId"] } else { "" }
                }

                if (-not $userId) {
                    Send-JsonResponse $response @{ isVip = $false; subscription = $null; message = "userId manquant" } 200
                    continue
                }

                $allSubs = Get-DbSubscriptions
                if ($allSubs.PSObject.Properties[$userId]) {
                    $sub = $allSubs.$userId
                    if ($sub.active -eq $true -and $sub.expiryDate) {
                        $now = Get-Date
                        $exp = [DateTime]::Parse($sub.expiryDate)
                        if ($exp -gt $now) {
                            $daysLeft = [Math]::Max(1, [Math]::Ceiling(($exp - $now).TotalDays))
                            Send-JsonResponse $response @{
                                isVip        = $true
                                daysLeft     = $daysLeft
                                subscription = $sub
                            }
                            continue
                        } else {
                            # Abonnement expire : desactivation automatique
                            $sub.active = $false
                            $sub.updatedAt = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
                            Save-DbSubscriptions $allSubs
                        }
                    }
                }

                Send-JsonResponse $response @{
                    isVip        = $false
                    subscription = $null
                    message      = "Aucun abonnement VIP actif"
                }
            } catch {
                Send-JsonResponse $response @{ isVip = $false; subscription = $null; message = $_.Exception.Message } 500
            }
            continue
        }

        # --------------------------------------------------------------------------
        # 5. API: REINITIALISATION DE L'ABONNEMENT (TESTS & PURGE)
        # POST /api/subscription/reset
        # --------------------------------------------------------------------------
        if ($rawPath -eq "api/subscription/reset" -and $request.HttpMethod -eq "POST") {
            try {
                $reader = New-Object System.IO.StreamReader($request.InputStream, [System.Text.Encoding]::UTF8)
                $bodyStr = $reader.ReadToEnd()
                $body = $bodyStr | ConvertFrom-Json
                $userId = if ($body.userId) { [string]$body.userId } else { "" }

                if ($userId) {
                    $allSubs = Get-DbSubscriptions
                    if ($allSubs.PSObject.Properties[$userId]) {
                        $allSubs.$userId.active = $false
                        $allSubs.$userId.expiryDate = (Get-Date).AddDays(-1).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
                        Save-DbSubscriptions $allSubs
                    }
                }
                Send-JsonResponse $response @{ success = $true; message = "Abonnement reinitialise" }
            } catch {
                Send-JsonResponse $response @{ success = $false; message = $_.Exception.Message } 500
            }
            continue
        }

        # Proxy endpoint for PayGateGlobal API Pay (v1)
        if ($rawPath -eq "api/pay" -and $request.HttpMethod -eq "POST") {
            try {
                $reader = New-Object System.IO.StreamReader($request.InputStream, [System.Text.Encoding]::UTF8)
                $body = $reader.ReadToEnd()
                $payRes = Invoke-RestMethod -Uri $PAYGATE_CONFIG.ApiPayUrl -Method Post -Body $body -ContentType "application/json"
                $jsonRes = $payRes | ConvertTo-Json -Compress
                $bytes = [System.Text.Encoding]::UTF8.GetBytes($jsonRes)
                $response.ContentType = "application/json; charset=utf-8"
                $response.ContentLength64 = $bytes.Length
                $response.OutputStream.Write($bytes, 0, $bytes.Length)
            } catch {
                $errJson = '{"status": 1, "message": "' + $_.Exception.Message.Replace('"', '\"') + '"}'
                $bytes = [System.Text.Encoding]::UTF8.GetBytes($errJson)
                $response.ContentType = "application/json; charset=utf-8"
                $response.StatusCode = 500
                $response.ContentLength64 = $bytes.Length
                $response.OutputStream.Write($bytes, 0, $bytes.Length)
            }
            $response.OutputStream.Close()
            continue
        }

        # Proxy endpoint for PayGateGlobal API Status (v2)
        if ($rawPath -eq "api/status" -and $request.HttpMethod -eq "POST") {
            try {
                $reader = New-Object System.IO.StreamReader($request.InputStream, [System.Text.Encoding]::UTF8)
                $body = $reader.ReadToEnd()
                $statusRes = Invoke-RestMethod -Uri $PAYGATE_CONFIG.ApiStatusUrl -Method Post -Body $body -ContentType "application/json"
                $jsonRes = $statusRes | ConvertTo-Json -Compress
                $bytes = [System.Text.Encoding]::UTF8.GetBytes($jsonRes)
                $response.ContentType = "application/json; charset=utf-8"
                $response.ContentLength64 = $bytes.Length
                $response.OutputStream.Write($bytes, 0, $bytes.Length)
            } catch {
                $errJson = '{"status": 1, "message": "' + $_.Exception.Message.Replace('"', '\"') + '"}'
                $bytes = [System.Text.Encoding]::UTF8.GetBytes($errJson)
                $response.ContentType = "application/json; charset=utf-8"
                $response.StatusCode = 500
                $response.ContentLength64 = $bytes.Length
                $response.OutputStream.Write($bytes, 0, $bytes.Length)
            }
            $response.OutputStream.Close()
            continue
        }

        # --------------------------------------------------------------------------
        # 6. SERVIR LES FICHIERS STATIQUES (HTML, CSS, JS, IMAGES)
        # --------------------------------------------------------------------------
        $staticPath = $rawPath
        if ([string]::IsNullOrWhiteSpace($staticPath)) {
            $staticPath = "index.html"
        }

        $filePath = Join-Path $folder $staticPath

        if (Test-Path $filePath -PathType Leaf) {
            $bytes = [System.IO.File]::ReadAllBytes($filePath)
            $ext = [System.IO.Path]::GetExtension($filePath).ToLower()
            
            $contentType = switch ($ext) {
                ".html" { "text/html; charset=utf-8" }
                ".js"   { "application/javascript; charset=utf-8" }
                ".json" { "application/json; charset=utf-8" }
                ".css"  { "text/css; charset=utf-8" }
                ".png"  { "image/png" }
                ".jpg"  { "image/jpeg" }
                ".svg"  { "image/svg+xml" }
                default { "application/octet-stream" }
            }

            $response.ContentType = $contentType
            $response.ContentLength64 = $bytes.Length
            $response.OutputStream.Write($bytes, 0, $bytes.Length)
        } else {
            $response.StatusCode = 404
            $msg = [System.Text.Encoding]::UTF8.GetBytes("Fichier non trouve")
            $response.OutputStream.Write($msg, 0, $msg.Length)
        }

        $response.OutputStream.Close()
    }
} catch {
    Write-Host "Arret du serveur ou port occupe." -ForegroundColor Yellow
} finally {
    $listener.Stop()
}
