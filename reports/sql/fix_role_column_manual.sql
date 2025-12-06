-- Fix Role column from int to nvarchar
ALTER TABLE Users DROP COLUMN Role;
ALTER TABLE Users ADD Role nvarchar(50) NOT NULL DEFAULT 'Trader';
