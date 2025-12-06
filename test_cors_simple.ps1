$headers = @{
    "Origin" = "http://localhost:3000"
    "Content-Type" = "application/json"
}

$body = @{
    email = "admin@test.com"
    password = "Admin123!"
} | ConvertTo-Json

try {
    $response = Invoke-RestMethod -Uri "http://localhost:7001/api/auth/login" -Method POST -Headers $headers -Body $body -ErrorAction Stop
    Write-Host "SUCCESS: CORS test passed!"
    Write-Host "Response: $response"
} catch {
    Write-Host "ERROR: CORS test failed!"
    Write-Host "Status: $($_.Exception.Response.StatusCode)"
    Write-Host "Message: $($_.Exception.Message)"
}
