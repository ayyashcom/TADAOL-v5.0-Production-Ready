# Install and Start TADAOL Frontend Script
Write-Host "Installing TADAOL Frontend dependencies..." -ForegroundColor Green

# Change to frontend directory
Set-Location "c:\TADAOL-Conversion\TadaolFrontend"

# Clean npm cache
Write-Host "Cleaning npm cache..." -ForegroundColor Yellow
npm cache clean --force

# Install dependencies
Write-Host "Installing dependencies..." -ForegroundColor Yellow
npm install --legacy-peer-deps

# Start frontend
Write-Host "Starting frontend..." -ForegroundColor Green
Set-Location "c:\TADAOL-Conversion\TadaolFrontend"
$env:PORT = "3000"
npm start
