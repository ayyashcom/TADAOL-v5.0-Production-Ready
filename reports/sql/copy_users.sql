INSERT INTO "Users" (id, email, passwordhash, firstname, lastname, role, isactive, createdat, updatedat) 
SELECT id, email, passwordhash, firstname, lastname, role, isactive, createdat, updatedat FROM users;
