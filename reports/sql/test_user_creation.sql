-- Create a test user directly with all required fields
INSERT INTO Users (
    Id, TenantId, Email, PasswordHash, FirstName, LastName, Role, 
    IsActive, CreatedAt, UpdatedAt, EmailVerified, AiConsent, 
    IsExpertMode, PreferredLanguage, Timezone, PhoneNumber
)
VALUES (
    NEWID(), 
    '00000000-0000-0000-0000-000000000001', 
    'testuser@example.com', 
    'hashed_password', 
    'Test', 
    'User', 
    'Trader', 
    1, 
    GETUTCDATE(), 
    GETUTCDATE(), 
    0, 
    1,
    0,
    'en-US',
    'UTC',
    '+1234567890'
);
