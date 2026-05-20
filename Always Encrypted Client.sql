--3. Always Encrypted (Azure SQL / SQL Server)
--Step 1 — Create Always Encrypted Column

--Usually done using SSMS Wizard.

--Example table:

CREATE TABLE Customers
(
    ID INT PRIMARY KEY,
    Name NVARCHAR(100),

    CreditCard NVARCHAR(100)
    COLLATE Latin1_General_BIN2
    ENCRYPTED WITH
    (
        COLUMN_ENCRYPTION_KEY = CEK1,
        ENCRYPTION_TYPE = Randomized,
        ALGORITHM = 'AEAD_AES_256_CBC_HMAC_SHA_256'
    )
);
--Important

CreditCard looks like NVARCHAR,

but SQL Server stores encrypted binary internally.

Step 2 — ASP.NET Core Connection String

MOST IMPORTANT STEP:

"Server=.;Database=SecureDB;
Trusted_Connection=True;
Column Encryption Setting=Enabled;"

This enables Always Encrypted support.

Without this:

❌ encrypted binary returned
❌ no automatic decryption

Step 3 — Insert Data

Normal EF Core code:

var customer = new Customer
{
    Name = "John",
    CreditCard = "1234-5678"
};

_context.Customers.Add(customer);

await _context.SaveChangesAsync();
What Happens Internally

Before SQL Server receives data:

"1234-5678"

becomes:

0x8A77BC991...

encrypted locally by SqlClient driver.

SQL Server Stores

Only encrypted binary.

DBA sees:

0x8A77BC991...

NOT card number.

Step 4 — Read Data

Normal query:

var customer = await _context.Customers.FirstAsync();

Console.WriteLine(customer.CreditCard);

Output:

1234-5678