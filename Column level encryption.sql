--2. Column level encryption

    CREATE MASTER KEY
    ENCRYPTION BY PASSWORD = 'StrongPassword123!';
    GO


    
    --Create certificate encryption
    CREATE CERTIFICATE MyCertificate
    WITH SUBJECT = 'Column Encryption';
    GO

    CREATE SYMMETRIC KEY MySymmetricKey
    WITH ALGORITHM = AES_256
    ENCRYPTION BY CERTIFICATE MyCertificate;
    GO

    --Create table
    CREATE TABLE Customers
    (
        ID INT PRIMARY KEY,
        Name VARCHAR(50),
        CreditCard VARCHAR(50)
    );

    INSERT INTO Customers VALUES
    (1, 'John', '1234-5678'),
    (2, 'Alice', '9999-8888');


    INSERT INTO Customers VALUES
    (1, 'John', '1234-5678'),
    (2, 'Alice', '9999-8888');

    ALTER TABLE Customers
    ADD TempCreditCard VARBINARY(MAX);
    GO


    OPEN SYMMETRIC KEY MySymmetricKey
    DECRYPTION BY CERTIFICATE MyCertificate;
    GO

    --Encrypt data
    UPDATE Customers
   SET TempCreditCard =
    EncryptByKey
    (
        Key_GUID('MySymmetricKey'),
        CreditCard
    );
    GO

    --Decrypt data query
    SELECT
    ID,
    Name,
    CONVERT(VARCHAR,
        DecryptByKey(TempCreditCard)
    ) AS DecryptedCard
    FROM Customers;
    GO
    -- it is import to open and close symmetric key
    CLOSE SYMMETRIC KEY MySymmetricKey;
    GO

    ---Alter table and drop column
    ALTER TABLE Customers
    DROP COLUMN CreditCard;
    GO

    EXEC sp_rename
    'Customers.TempCreditCard',
    'CreditCard',
    'COLUMN';
    GO

    select * from Customers

    --Backup
    BACKUP CERTIFICATE MyCertificate
    TO FILE = 'C:\Backup\MyCertificate.cer'
    WITH PRIVATE KEY
    (
        FILE = 'C:\Backup\MyCertificate.pvk',
        ENCRYPTION BY PASSWORD = 'StrongBackupPassword123!'
    );
    GO
    
    --Restore
    CREATE MASTER KEY
    ENCRYPTION BY PASSWORD = 'StrongPassword123!';
    GO

    CREATE CERTIFICATE MyCertificate
    FROM FILE = 'C:\Backup\MyCertificate.cer'
    WITH PRIVATE KEY
    (
        FILE = 'C:\Backup\MyCertificate.pvk',
        DECRYPTION BY PASSWORD = 'StrongBackupPassword123!'
    );
    GO

    select * from Customers
    OPEN SYMMETRIC KEY MySymmetricKey
    DECRYPTION BY CERTIFICATE MyCertificate;
    GO

    SELECT
    ID,
    Name,
    CONVERT(VARCHAR,
        DecryptByKey(CreditCard)
    ) AS CreditCard
    FROM Customers;
    GO

    CLOSE SYMMETRIC KEY MySymmetricKey;
    GO