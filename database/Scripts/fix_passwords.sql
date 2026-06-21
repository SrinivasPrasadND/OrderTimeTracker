-- Fix: update all users with the correct BCrypt hash for Password@123
-- Hash generated via BCrypt.Net.BCrypt.HashPassword("Password@123", 11)
UPDATE OrderOperationsDB.dbo.Users
SET PasswordHash = '$2a$11$2/UQzZUoE7TzGUjgsmxUveNzM6wmQbKN0uSnZttuWKdAZeNsNsK7G'
WHERE IsActive = 1;

SELECT Email, LEFT(PasswordHash, 30) AS HashStart FROM OrderOperationsDB.dbo.Users;
