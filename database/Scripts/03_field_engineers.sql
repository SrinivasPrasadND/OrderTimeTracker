-- Field Engineers table
CREATE TABLE FieldEngineers (
    FieldEngineerID INT          PRIMARY KEY IDENTITY(1,1),
    Name            NVARCHAR(150) NOT NULL,
    Email           NVARCHAR(200) NULL,
    Phone           NVARCHAR(50)  NULL,
    Region          NVARCHAR(50)  NULL,
    Notes           NVARCHAR(500) NULL,
    IsActive        BIT           NOT NULL DEFAULT 1,
    CreatedAt       DATETIME2     NOT NULL DEFAULT GETUTCDATE()
);

-- Seed data
INSERT INTO FieldEngineers (Name, Email, Phone, Region, Notes) VALUES
    ('Jonathan Bamford', 'j.bamford@techfield.com',   '+44 7700 900123', 'EMEA', 'Senior FE, specialises in network infrastructure'),
    ('Mark Bamford',     'm.bamford@techfield.com',   '+44 7700 900124', 'EMEA', 'Certified in Cisco and Juniper deployments'),
    ('Nutt Jessie',      'j.nutt@apaceng.com',        '+65 9123 4567',   'APAC', 'Based in Singapore, covers SEA region'),
    ('Wharton, Hap',     'h.wharton@fieldops.com',    '+1 415 555 0198', 'EMEA', 'Available Mon–Fri, requires 48h notice'),
    ('David Rigby',      'd.rigby@rigbytech.co.uk',   '+44 7911 223344', 'EMEA', 'Specialises in high-voltage survey equipment'),
    ('Jaura Imran',      'i.jaura@apaceng.com',       '+60 12 345 6789', 'APAC', 'Covers Malaysia and Indonesia'),
    ('Peters Andrew',    'a.peters@fieldops.com',     '+31 6 1234 5678', 'EMEA', 'Dutch-based, fluent in English, Dutch, German'),
    ('Ofer, Karen',      'k.ofer@apaceng.com',        '+61 4 1234 5678', 'APAC', 'Australia-based, covers ANZ');
