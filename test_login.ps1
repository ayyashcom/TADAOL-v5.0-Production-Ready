$loginData = @{
    email = "admin@tadaol.com"
    password = "Admin123!"
} | ConvertTo-Json

try {
    $response = Invoke-RestMethod -Uri 'http://localhost:7001/api/v1.0/Auth/login' -Method Post -ContentType 'application/json' -Body $loginData
    Write-Host "Login Response Status Code: 200 OK"
    Write-Host "Login Response:"
    $response | ConvertTo-Json -Depth 10
} catch {
    Write-Host "Error occurred: $($_.Exception.Message)"
    if ($_.Exception.Response) {
        Write-Host "Status Code: $($_.Exception.Response.StatusCode)"
    }
}
