---4. TLS/SSL Encryption (Data in Transit)

Encrypts traffic between:

application
SQL server

Prevents network sniffing.

SQL Server Example

Connection string:

Encrypt=True;
TrustServerCertificate=False;
Azure SQL

Encryption in transit is enabled by default.

5. Backup Encryption

Encrypts database backup files.

Example
BACKUP DATABASE MyDB
TO DISK = 'C:\backup.bak'
WITH ENCRYPTION (
    ALGORITHM = AES_256,
    SERVER CERTIFICATE = MyTDECert
);
Azure SQL Encryption

Azure SQL supports:

TDE enabled by default
Always Encrypted
Key Vault integration
Customer-managed keys (CMK)
Azure Key Vault Integration

You can store encryption keys in:

Azure Key Vault
Managed HSM

This improves enterprise security.

Common Encryption Algorithms
Algorithm	Usage
AES_256	Most common
RSA	Key exchange
SHA-256	Hashing
Triple DES	Legacy