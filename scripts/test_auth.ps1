# Test authentication and get token
$body = @{
    email = "admin@example.com"
    password = "Admin123!"
} | ConvertTo-Json

try {
    $response = Invoke-RestMethod -Uri 'http://localhost:7002/api/auth/login' -Method Post -ContentType 'application/json' -Body $body
    Write-Output "Login successful!"
    Write-Output "Token: $($response.token)"
    $response.token | Out-File -FilePath "scripts/auth_token.txt" -Encoding UTF8
    Write-Output "Token saved to scripts/auth_token.txt"
} catch {
    Write-Output "Login failed: $($_.Exception.Message)"
}
