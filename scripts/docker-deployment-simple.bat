@echo off
echo Starting simple Docker deployment...
echo.

echo Stopping existing containers...
docker-compose down

echo Building and starting frontend only...
docker-compose up --build frontend -d

echo.
echo Frontend deployment completed!
echo Access the application at: http://localhost:3000
echo.
echo To view logs: docker-compose logs -f frontend
echo To stop: docker-compose down
