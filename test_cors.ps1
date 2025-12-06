$body = @{
    email = "admin@test.com"
    password = "Admin123!"
} | ConvertTo-Json

$headers = @{
    "Content-Type" = "application/json"
    "Origin" = "http://localhost:3000"
}

try {
    $response = Invoke-RestMethod -Uri "http://localhost:7001/api/auth/login" -Method POST -Body $body -Headers $headers
    Write-Host "✅ SUCCESS: Login API call with CORS header successful!"
    Write-Host "Response: $($response | ConvertTo-Json -Depth 10)"
} catch {
    Write-Host "❌ FAILED: Login API call failed"
    Write-Host "Error: $($_.Exception.Message)"
    Write-Host "StatusCode: $($_.Exception.Response.StatusCode)"
    if ($_.Exception.Response) {
        $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
        $reader.BaseStream.Position = 0
        $errorBody = $reader.ReadToEnd()
        Write-Host "Error Body: $errorBody"
    }
}
