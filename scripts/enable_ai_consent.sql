-- Enable AI Consent for admin user
-- This enables auto-trading functionality

UPDATE Users 
SET AiConsent = 1 
WHERE Email LIKE '%admin%' OR Username LIKE '%admin%';

-- Verify the update
SELECT Id, Email, Username, AiConsent 
FROM Users 
WHERE Email LIKE '%admin%' OR Username LIKE '%admin%';
