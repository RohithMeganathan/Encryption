--1. Transparent Data Encryption (TDE)
    --Create
    --Master changes
    CREATE DATABASE MySecureDB;
    GO

    CREATE MASTER KEY
    ENCRYPTION BY PASSWORD = 'StrongPassword123!';
    GO

    CREATE CERTIFICATE MyTDECert
    WITH SUBJECT = 'Certificate for TDE';
    GO

	
    --Db changes
    CREATE DATABASE ENCRYPTION KEY
    WITH ALGORITHM = AES_256
    ENCRYPTION BY SERVER CERTIFICATE MyTDECert;
    GO

    ALTER DATABASE MySecureDB
    SET ENCRYPTION ON;

    SELECT
        db_name(database_id) AS DatabaseName,
        encryption_state,
        percent_complete
    FROM sys.dm_database_encryption_keys;
    GO

    USE MySecureDB;
    GO

    CREATE TABLE Employees
    (
        ID INT,
        Name VARCHAR(50),
        Salary INT
    );
    GO

    INSERT INTO Employees
    VALUES (1, 'John', 5000);
    GO

    SELECT * FROM Employees;
    GO

    --Backup certificate
    BACKUP CERTIFICATE MyTDECert
    TO FILE = 'D:\SqlEncryption\MyTDECert.cer'
    WITH PRIVATE KEY
    (
        FILE = 'D:\SqlEncryption\MyTDECert.pvk',
        ENCRYPTION BY PASSWORD = 'BackupPassword123!'
    );
    GO

    --Restore
    --Copy file to new server .bak .cer .pvk
    CREATE MASTER KEY
    ENCRYPTION BY PASSWORD = 'NewMasterKeyPassword!';
    GO

    USE master;
    GO
    CREATE CERTIFICATE MyTDECert
    FROM FILE = 'D:\TDEBackup\MyTDECert.cer'
    WITH PRIVATE KEY
    (
        FILE = 'D:\TDEBackup\MyTDECert.pvk',
        DECRYPTION BY PASSWORD = 'BackupPassword123!'
    );
    GO

    --Restore backup
    RESTORE FILELISTONLY
    FROM DISK = 'D:\Backup\MySecureDB.bak';
    GO

    RESTORE DATABASE MySecureDB
    FROM DISK = 'D:\Backup\MySecureDB.bak'
    WITH
    MOVE 'MySecureDB' TO 'D:\MSSQL\Data\MySecureDB.mdf',
    MOVE 'MySecureDB_log' TO 'D:\MSSQL\Log\MySecureDB_log.ldf',
    RECOVERY;
    GO

    SELECT
    db_name(database_id) AS DatabaseName,
    encryption_state
    FROM sys.dm_database_encryption_keys;
    GO

