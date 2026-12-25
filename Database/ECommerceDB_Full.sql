IF DB_ID(N'ECommerceDB') IS NULL CREATE DATABASE ECommerceDB;
GO
USE ECommerceDB;
GO
SET ANSI_NULLS ON; SET QUOTED_IDENTIFIER ON; SET XACT_ABORT ON;
GO
IF OBJECT_ID(N'dbo.Users') IS NOT NULL
BEGIN
    RAISERROR(N'Tables already exist. Script stopped.',16,1);
    SET NOEXEC ON;
END
GO
BEGIN TRANSACTION;

CREATE TABLE dbo.Roles(RoleID INT IDENTITY PRIMARY KEY, RoleName NVARCHAR(50) NOT NULL UNIQUE, CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL);
CREATE TABLE dbo.Users(UserID INT IDENTITY PRIMARY KEY, FullName NVARCHAR(100) NOT NULL, Email NVARCHAR(150) NOT NULL UNIQUE, Mobile VARCHAR(20) NULL,
 PasswordHash VARBINARY(64) NOT NULL, PasswordSalt VARBINARY(32) NOT NULL, PasswordIterations INT NOT NULL CHECK(PasswordIterations>0),
 FailedLoginCount INT NOT NULL DEFAULT 0, LockoutEnd DATETIME2(0) NULL, LastLoginDate DATETIME2(0) NULL, IsActive BIT NOT NULL DEFAULT 1, CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL);
CREATE TABLE dbo.UserRoles(UserRoleID INT IDENTITY PRIMARY KEY, UserID INT NOT NULL REFERENCES dbo.Users, RoleID INT NOT NULL REFERENCES dbo.Roles, CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL, UNIQUE(UserID,RoleID));
CREATE TABLE dbo.Permissions(PermissionID INT IDENTITY PRIMARY KEY, PermissionKey VARCHAR(80) NOT NULL UNIQUE, ModuleName NVARCHAR(60) NOT NULL, CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL);
CREATE TABLE dbo.AdminPermissions(AdminPermissionID INT IDENTITY PRIMARY KEY, UserID INT NOT NULL REFERENCES dbo.Users, PermissionID INT NOT NULL REFERENCES dbo.Permissions,
 CanView BIT NOT NULL DEFAULT 0, CanAdd BIT NOT NULL DEFAULT 0, CanEdit BIT NOT NULL DEFAULT 0, CanDelete BIT NOT NULL DEFAULT 0, CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL, UNIQUE(UserID,PermissionID));
CREATE TABLE dbo.AuditLogs(AuditID BIGINT IDENTITY PRIMARY KEY, UserID INT NULL REFERENCES dbo.Users, Action NVARCHAR(100) NOT NULL, TableName SYSNAME NULL,
 RecordID INT NULL, OldValue NVARCHAR(MAX) NULL, NewValue NVARCHAR(MAX) NULL, IPAddress VARCHAR(45) NULL, CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL);
CREATE TABLE dbo.Customers(CustomerID INT IDENTITY PRIMARY KEY, UserID INT NOT NULL UNIQUE REFERENCES dbo.Users, Gender NVARCHAR(10) NULL, DateOfBirth DATE NULL, CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL);
CREATE TABLE dbo.CustomerAddresses(AddressID INT IDENTITY PRIMARY KEY, CustomerID INT NOT NULL REFERENCES dbo.Customers, RecipientName NVARCHAR(100) NOT NULL, Mobile VARCHAR(20) NOT NULL,
 AddressLine NVARCHAR(300) NOT NULL, Area NVARCHAR(100) NOT NULL, District NVARCHAR(60) NOT NULL, IsInsideDhaka BIT NOT NULL, IsDefault BIT NOT NULL DEFAULT 0, IsActive BIT NOT NULL DEFAULT 1, CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL);
CREATE TABLE dbo.Sellers(SellerID INT IDENTITY PRIMARY KEY, UserID INT NOT NULL UNIQUE REFERENCES dbo.Users, StoreName NVARCHAR(150) NOT NULL, StoreSlug NVARCHAR(160) NOT NULL UNIQUE,
 LogoPath NVARCHAR(260) NULL, Description NVARCHAR(1000) NULL, Address NVARCHAR(300) NOT NULL, ApprovalStatus TINYINT NOT NULL DEFAULT 0 CHECK(ApprovalStatus IN(0,1,2)),
 ApprovedBy INT NULL REFERENCES dbo.Users, ApprovedDate DATETIME2(0) NULL, IsActive BIT NOT NULL DEFAULT 1, CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL);
CREATE TABLE dbo.SellerDocuments(DocumentID INT IDENTITY PRIMARY KEY, SellerID INT NOT NULL REFERENCES dbo.Sellers, DocumentType NVARCHAR(50) NOT NULL, FilePath NVARCHAR(260) NOT NULL,
 VerifyStatus TINYINT NOT NULL DEFAULT 0 CHECK(VerifyStatus IN(0,1,2)), VerifiedBy INT NULL REFERENCES dbo.Users, CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL);
CREATE TABLE dbo.Categories(CategoryID INT IDENTITY PRIMARY KEY, ParentCategoryID INT NULL REFERENCES dbo.Categories, CategoryName NVARCHAR(100) NOT NULL, Slug NVARCHAR(120) NOT NULL UNIQUE,
 ImagePath NVARCHAR(260) NULL, SortOrder INT NOT NULL DEFAULT 0, IsActive BIT NOT NULL DEFAULT 1, CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL);
CREATE TABLE dbo.Brands(BrandID INT IDENTITY PRIMARY KEY, BrandName NVARCHAR(100) NOT NULL UNIQUE, LogoPath NVARCHAR(260) NULL, IsActive BIT NOT NULL DEFAULT 1, CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL);
CREATE TABLE dbo.Products(ProductID INT IDENTITY PRIMARY KEY, ProductCode VARCHAR(30) NOT NULL UNIQUE, ProductName NVARCHAR(200) NOT NULL, CategoryID INT NOT NULL REFERENCES dbo.Categories,
 BrandID INT NULL REFERENCES dbo.Brands, SellerID INT NULL REFERENCES dbo.Sellers, Description NVARCHAR(MAX) NULL,
 PurchasePrice DECIMAL(18,2) NOT NULL CHECK(PurchasePrice>=0), SalePrice DECIMAL(18,2) NOT NULL CHECK(SalePrice>=0), StockQty INT NOT NULL DEFAULT 0 CHECK(StockQty>=0),
 IsApproved BIT NOT NULL DEFAULT 0, IsActive BIT NOT NULL DEFAULT 1, ApprovalStatus TINYINT NOT NULL DEFAULT 0 CHECK(ApprovalStatus IN(0,1,2)),
 ApprovedBy INT NULL REFERENCES dbo.Users, RejectReason NVARCHAR(300) NULL, CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL);
CREATE TABLE dbo.ProductImages(ImageID INT IDENTITY PRIMARY KEY, ProductID INT NOT NULL REFERENCES dbo.Products, ImagePath NVARCHAR(260) NOT NULL, IsMain BIT NOT NULL DEFAULT 0, SortOrder INT NOT NULL DEFAULT 0, CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL);
CREATE TABLE dbo.ProductAttributes(AttributeID INT IDENTITY PRIMARY KEY, ProductID INT NOT NULL REFERENCES dbo.Products, AttributeName NVARCHAR(20) NOT NULL CHECK(AttributeName IN(N'Size',N'Color')),
 AttributeValue NVARCHAR(50) NOT NULL, CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL, UNIQUE(ProductID,AttributeName,AttributeValue));
CREATE TABLE dbo.ProductVariants(VariantID INT IDENTITY PRIMARY KEY, ProductID INT NOT NULL REFERENCES dbo.Products, SizeAttributeID INT NULL REFERENCES dbo.ProductAttributes,
 ColorAttributeID INT NULL REFERENCES dbo.ProductAttributes, SKU VARCHAR(50) NOT NULL UNIQUE, PriceAdjustment DECIMAL(18,2) NOT NULL DEFAULT 0, IsDefault BIT NOT NULL DEFAULT 0,
 IsActive BIT NOT NULL DEFAULT 1, CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL, UNIQUE(ProductID,SizeAttributeID,ColorAttributeID));
CREATE TABLE dbo.ProductStock(StockID INT IDENTITY PRIMARY KEY, VariantID INT NOT NULL UNIQUE REFERENCES dbo.ProductVariants, Quantity INT NOT NULL DEFAULT 0 CHECK(Quantity>=0),
 LowStockLevel INT NOT NULL DEFAULT 5 CHECK(LowStockLevel>=0), RowVer ROWVERSION, CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL);
CREATE TABLE dbo.ShoppingCart(CartID INT IDENTITY PRIMARY KEY, CustomerID INT NOT NULL UNIQUE REFERENCES dbo.Customers, CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL);
CREATE TABLE dbo.CartDetails(CartDetailID INT IDENTITY PRIMARY KEY, CartID INT NOT NULL REFERENCES dbo.ShoppingCart, VariantID INT NOT NULL REFERENCES dbo.ProductVariants,
 Quantity INT NOT NULL CHECK(Quantity>0), CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL, UNIQUE(CartID,VariantID));
CREATE TABLE dbo.Wishlists(WishlistID INT IDENTITY PRIMARY KEY, CustomerID INT NOT NULL REFERENCES dbo.Customers, ProductID INT NOT NULL REFERENCES dbo.Products, CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL, UNIQUE(CustomerID,ProductID));
CREATE TABLE dbo.Coupons(CouponID INT IDENTITY PRIMARY KEY, CouponCode VARCHAR(30) NOT NULL UNIQUE, DiscountType TINYINT NOT NULL CHECK(DiscountType IN(1,2)),
 DiscountValue DECIMAL(18,2) NOT NULL CHECK(DiscountValue>0), MinOrderAmount DECIMAL(18,2) NOT NULL DEFAULT 0, MaxDiscount DECIMAL(18,2) NULL, StartDate DATETIME2(0) NOT NULL, EndDate DATETIME2(0) NOT NULL,
 UsageLimit INT NULL, PerCustomerLimit INT NOT NULL DEFAULT 1, IsActive BIT NOT NULL DEFAULT 1, CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL, CHECK(EndDate>StartDate), CHECK(DiscountType<>1 OR DiscountValue<=100));
CREATE TABLE dbo.ShippingMethods(ShippingMethodID INT IDENTITY PRIMARY KEY, MethodName NVARCHAR(100) NOT NULL, ZoneType TINYINT NOT NULL CHECK(ZoneType IN(1,2,3)),
 Charge DECIMAL(18,2) NOT NULL CHECK(Charge>=0), IsActive BIT NOT NULL DEFAULT 1, CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL);
CREATE TABLE dbo.Orders(OrderID INT IDENTITY PRIMARY KEY, OrderNo VARCHAR(20) NOT NULL UNIQUE, CustomerID INT NOT NULL REFERENCES dbo.Customers,
 SubTotal DECIMAL(18,2) NOT NULL CHECK(SubTotal>=0), DiscountAmount DECIMAL(18,2) NOT NULL DEFAULT 0, DeliveryCharge DECIMAL(18,2) NOT NULL DEFAULT 0, GrandTotal DECIMAL(18,2) NOT NULL CHECK(GrandTotal>=0),
 CouponID INT NULL REFERENCES dbo.Coupons, OrderStatus TINYINT NOT NULL DEFAULT 1 CHECK(OrderStatus BETWEEN 1 AND 9), PaymentStatus TINYINT NOT NULL DEFAULT 0 CHECK(PaymentStatus BETWEEN 0 AND 4),
 RecipientName NVARCHAR(100) NOT NULL, Mobile VARCHAR(20) NOT NULL, AddressLine NVARCHAR(300) NOT NULL, Area NVARCHAR(100) NOT NULL, District NVARCHAR(60) NOT NULL, CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL);
CREATE TABLE dbo.OrderDetails(OrderDetailID INT IDENTITY PRIMARY KEY, OrderID INT NOT NULL REFERENCES dbo.Orders, ProductID INT NOT NULL REFERENCES dbo.Products, VariantID INT NOT NULL REFERENCES dbo.ProductVariants,
 ProductCode VARCHAR(30) NOT NULL, ProductName NVARCHAR(200) NOT NULL, VariantText NVARCHAR(120) NULL, UnitPrice DECIMAL(18,2) NOT NULL CHECK(UnitPrice>=0), Quantity INT NOT NULL CHECK(Quantity>0),
 DiscountAmount DECIMAL(18,2) NOT NULL DEFAULT 0, LineTotal DECIMAL(18,2) NOT NULL CHECK(LineTotal>=0), CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL);
CREATE TABLE dbo.StockTransactions(StockTxnID BIGINT IDENTITY PRIMARY KEY, VariantID INT NOT NULL REFERENCES dbo.ProductVariants, TxnType TINYINT NOT NULL, QtyChange INT NOT NULL, BalanceAfter INT NOT NULL CHECK(BalanceAfter>=0),
 RefOrderID INT NULL REFERENCES dbo.Orders, Remarks NVARCHAR(300) NULL, CreatedBy INT NOT NULL REFERENCES dbo.Users, CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL);
CREATE TABLE dbo.CouponUsages(UsageID INT IDENTITY PRIMARY KEY, CouponID INT NOT NULL REFERENCES dbo.Coupons, OrderID INT NOT NULL UNIQUE REFERENCES dbo.Orders, CustomerID INT NOT NULL REFERENCES dbo.Customers,
 DiscountAmount DECIMAL(18,2) NOT NULL CHECK(DiscountAmount>=0), CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL);
CREATE TABLE dbo.SellerOrders(SellerOrderID INT IDENTITY PRIMARY KEY, OrderID INT NOT NULL REFERENCES dbo.Orders, SellerID INT NULL REFERENCES dbo.Sellers, SellerOrderNo VARCHAR(25) NOT NULL UNIQUE,
 SubTotal DECIMAL(18,2) NOT NULL, DiscountAmount DECIMAL(18,2) NOT NULL DEFAULT 0, DeliveryCharge DECIMAL(18,2) NOT NULL DEFAULT 0, TotalAmount DECIMAL(18,2) NOT NULL CHECK(TotalAmount>=0),
 ShippingMethodID INT NOT NULL REFERENCES dbo.ShippingMethods, OrderStatus TINYINT NOT NULL DEFAULT 1 CHECK(OrderStatus BETWEEN 1 AND 9), CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL, UNIQUE(OrderID,SellerID));
CREATE TABLE dbo.SellerOrderDetails(SellerOrderDetailID INT IDENTITY PRIMARY KEY, SellerOrderID INT NOT NULL REFERENCES dbo.SellerOrders, OrderDetailID INT NOT NULL UNIQUE REFERENCES dbo.OrderDetails,
 CommissionType TINYINT NULL CHECK(CommissionType IN(1,2)), CommissionValue DECIMAL(18,2) NOT NULL DEFAULT 0, CommissionAmount DECIMAL(18,2) NOT NULL DEFAULT 0, SellerEarning DECIMAL(18,2) NOT NULL DEFAULT 0, CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL);
CREATE TABLE dbo.OrderStatusHistory(HistoryID BIGINT IDENTITY PRIMARY KEY, OrderID INT NOT NULL REFERENCES dbo.Orders, SellerOrderID INT NULL REFERENCES dbo.SellerOrders, PreviousStatus TINYINT NULL,
 NewStatus TINYINT NOT NULL CHECK(NewStatus BETWEEN 1 AND 9), ChangedBy INT NOT NULL REFERENCES dbo.Users, ChangedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), Remarks NVARCHAR(500) NULL, CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL);
CREATE TABLE dbo.Payments(PaymentID INT IDENTITY PRIMARY KEY, OrderID INT NOT NULL REFERENCES dbo.Orders, PaymentMethod TINYINT NOT NULL CHECK(PaymentMethod BETWEEN 1 AND 5), TransactionID VARCHAR(60) NULL,
 SenderNumber VARCHAR(20) NULL, Amount DECIMAL(18,2) NOT NULL CHECK(Amount>0), PaymentStatus TINYINT NOT NULL DEFAULT 0 CHECK(PaymentStatus BETWEEN 0 AND 4), PaymentDate DATETIME2(0) NULL,
 VerifiedBy INT NULL REFERENCES dbo.Users, VerifiedDate DATETIME2(0) NULL, CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL);
CREATE TABLE dbo.PaymentTransactions(PaymentTxnID BIGINT IDENTITY PRIMARY KEY, PaymentID INT NOT NULL REFERENCES dbo.Payments, ActionType NVARCHAR(30) NOT NULL, Amount DECIMAL(18,2) NOT NULL,
 GatewayResponse NVARCHAR(MAX) NULL, CreatedBy INT NULL REFERENCES dbo.Users, CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL);
CREATE TABLE dbo.CommissionRules(RuleID INT IDENTITY PRIMARY KEY, SellerID INT NULL REFERENCES dbo.Sellers, CategoryID INT NULL REFERENCES dbo.Categories, CommissionType TINYINT NOT NULL CHECK(CommissionType IN(1,2)),
 CommissionValue DECIMAL(18,2) NOT NULL CHECK(CommissionValue>=0), EffectiveFrom DATETIME2(0) NOT NULL, EffectiveTo DATETIME2(0) NULL, IsActive BIT NOT NULL DEFAULT 1, CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL,
 CHECK(CommissionType<>1 OR CommissionValue<=100), CHECK(EffectiveTo>EffectiveFrom));
CREATE TABLE dbo.SellerPayouts(PayoutID INT IDENTITY PRIMARY KEY, SellerID INT NOT NULL REFERENCES dbo.Sellers, Amount DECIMAL(18,2) NOT NULL CHECK(Amount>0), PayoutMethod NVARCHAR(30) NOT NULL,
 ReferenceNo VARCHAR(60) NULL, Status TINYINT NOT NULL DEFAULT 0, PaidDate DATETIME2(0) NULL, PaidBy INT NULL REFERENCES dbo.Users, CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL);
CREATE TABLE dbo.SellerCommissions(CommissionID INT IDENTITY PRIMARY KEY, SellerID INT NOT NULL REFERENCES dbo.Sellers, SellerOrderDetailID INT NOT NULL REFERENCES dbo.SellerOrderDetails,
 EntryType TINYINT NOT NULL CHECK(EntryType IN(1,2)), SaleAmount DECIMAL(18,2) NOT NULL, CommissionAmount DECIMAL(18,2) NOT NULL, SellerAmount DECIMAL(18,2) NOT NULL,
 PayoutID INT NULL REFERENCES dbo.SellerPayouts, CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL, UNIQUE(SellerOrderDetailID,EntryType));
CREATE TABLE dbo.Shipments(ShipmentID INT IDENTITY PRIMARY KEY, SellerOrderID INT NOT NULL REFERENCES dbo.SellerOrders, CourierName NVARCHAR(100) NULL, TrackingNumber VARCHAR(80) NULL,
 ShipmentDate DATETIME2(0) NULL, DeliveryStatus TINYINT NOT NULL DEFAULT 0, DeliveredDate DATETIME2(0) NULL, CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL);
CREATE TABLE dbo.ProductReviews(ReviewID INT IDENTITY PRIMARY KEY, ProductID INT NOT NULL REFERENCES dbo.Products, CustomerID INT NOT NULL REFERENCES dbo.Customers,
 OrderDetailID INT NOT NULL UNIQUE REFERENCES dbo.OrderDetails, Rating TINYINT NOT NULL CHECK(Rating BETWEEN 1 AND 5), ReviewText NVARCHAR(1000) NULL, IsApproved BIT NOT NULL DEFAULT 0, CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL);
CREATE TABLE dbo.WebsiteSettings(SettingID INT IDENTITY PRIMARY KEY, SettingKey VARCHAR(80) NOT NULL UNIQUE, SettingValue NVARCHAR(MAX) NULL, CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL);
CREATE TABLE dbo.ContactMessages(MessageID INT IDENTITY PRIMARY KEY, Name NVARCHAR(100) NOT NULL, Email NVARCHAR(150) NOT NULL, Subject NVARCHAR(150) NOT NULL, Message NVARCHAR(2000) NOT NULL, IsRead BIT NOT NULL DEFAULT 0, CreatedDate DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(), UpdatedDate DATETIME2(0) NULL);

COMMIT TRANSACTION;
GO
SET NOEXEC OFF;
GO

USE ECommerceDB;
GO
SET ANSI_NULLS ON; SET QUOTED_IDENTIFIER ON; SET ANSI_PADDING ON; SET ANSI_WARNINGS ON; SET ARITHABORT ON; SET CONCAT_NULL_YIELDS_NULL ON; SET NUMERIC_ROUNDABORT OFF;
GO
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name=N'UX_Users_Mobile' AND object_id=OBJECT_ID(N'dbo.Users'))
    CREATE UNIQUE INDEX UX_Users_Mobile ON dbo.Users(Mobile) WHERE Mobile IS NOT NULL;
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name=N'UX_Payments_Txn' AND object_id=OBJECT_ID(N'dbo.Payments'))
    CREATE UNIQUE INDEX UX_Payments_Txn ON dbo.Payments(PaymentMethod,TransactionID) WHERE TransactionID IS NOT NULL AND PaymentStatus<>3;
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name=N'IX_Products_CategoryID_IsApproved_IsActive' AND object_id=OBJECT_ID(N'dbo.Products'))
    CREATE INDEX IX_Products_CategoryID_IsApproved_IsActive ON dbo.Products(CategoryID,IsApproved,IsActive);
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name=N'IX_Products_SellerID' AND object_id=OBJECT_ID(N'dbo.Products'))
    CREATE INDEX IX_Products_SellerID ON dbo.Products(SellerID);
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name=N'IX_Products_BrandID' AND object_id=OBJECT_ID(N'dbo.Products'))
    CREATE INDEX IX_Products_BrandID ON dbo.Products(BrandID);
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name=N'IX_Products_ProductName' AND object_id=OBJECT_ID(N'dbo.Products'))
    CREATE INDEX IX_Products_ProductName ON dbo.Products(ProductName);
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name=N'IX_Orders_CustomerID_CreatedDate' AND object_id=OBJECT_ID(N'dbo.Orders'))
    CREATE INDEX IX_Orders_CustomerID_CreatedDate ON dbo.Orders(CustomerID,CreatedDate);
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name=N'IX_Orders_OrderStatus_CreatedDate' AND object_id=OBJECT_ID(N'dbo.Orders'))
    CREATE INDEX IX_Orders_OrderStatus_CreatedDate ON dbo.Orders(OrderStatus,CreatedDate);
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name=N'IX_SellerOrders_SellerID_OrderStatus_CreatedDate' AND object_id=OBJECT_ID(N'dbo.SellerOrders'))
    CREATE INDEX IX_SellerOrders_SellerID_OrderStatus_CreatedDate ON dbo.SellerOrders(SellerID,OrderStatus,CreatedDate);
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name=N'IX_OrderDetails_OrderID' AND object_id=OBJECT_ID(N'dbo.OrderDetails'))
    CREATE INDEX IX_OrderDetails_OrderID ON dbo.OrderDetails(OrderID);
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name=N'IX_Payments_OrderID_PaymentStatus' AND object_id=OBJECT_ID(N'dbo.Payments'))
    CREATE INDEX IX_Payments_OrderID_PaymentStatus ON dbo.Payments(OrderID,PaymentStatus);
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name=N'IX_SellerCommissions_SellerID_PayoutID' AND object_id=OBJECT_ID(N'dbo.SellerCommissions'))
    CREATE INDEX IX_SellerCommissions_SellerID_PayoutID ON dbo.SellerCommissions(SellerID,PayoutID);
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name=N'IX_AuditLogs_CreatedDate' AND object_id=OBJECT_ID(N'dbo.AuditLogs'))
    CREATE INDEX IX_AuditLogs_CreatedDate ON dbo.AuditLogs(CreatedDate);
GO

USE ECommerceDB;
GO
SET XACT_ABORT ON;
BEGIN TRANSACTION;

INSERT dbo.Roles(RoleName)
SELECT v.n FROM (VALUES(N'SuperAdmin'),(N'Admin'),(N'Seller'),(N'Customer')) v(n)
WHERE NOT EXISTS(SELECT 1 FROM dbo.Roles r WHERE r.RoleName=v.n);

INSERT dbo.Permissions(PermissionKey,ModuleName)
SELECT v.k,v.k FROM (VALUES('Dashboard'),('Category'),('Brand'),('Product'),('ProductImage'),('ProductVariant'),('Seller'),('SellerApproval'),
 ('ProductApproval'),('Customer'),('Order'),('Inventory'),('Payment'),('Delivery'),('Coupon'),('Commission'),('Payout'),('SalesReport'),
 ('User'),('RolePermission'),('WebsiteSettings')) v(k)
WHERE NOT EXISTS(SELECT 1 FROM dbo.Permissions p WHERE p.PermissionKey=v.k);

-- Sample charges: Admin can change them later
IF NOT EXISTS(SELECT 1 FROM dbo.ShippingMethods)
    INSERT dbo.ShippingMethods(MethodName,ZoneType,Charge) VALUES(N'Inside Dhaka',1,60),(N'Outside Dhaka',2,120);

IF NOT EXISTS(SELECT 1 FROM dbo.WebsiteSettings WHERE SettingKey='SiteName')
    INSERT dbo.WebsiteSettings(SettingKey,SettingValue) VALUES('SiteName',N'ECommerce');

COMMIT TRANSACTION;
GO

USE ECommerceDB;
GO
SET ANSI_NULLS ON; SET QUOTED_IDENTIFIER ON;
GO
IF OBJECT_ID(N'dbo.usp_Role_GetByUser',N'P') IS NULL EXEC(N'CREATE PROCEDURE dbo.usp_Role_GetByUser AS RETURN 0;');
GO
ALTER PROCEDURE dbo.usp_Role_GetByUser
  @UserID INT
AS
BEGIN
  SET NOCOUNT ON; SET XACT_ABORT ON;
  SELECT r.RoleName FROM dbo.UserRoles ur JOIN dbo.Roles r ON r.RoleID=ur.RoleID
  JOIN dbo.Users u ON u.UserID=ur.UserID WHERE u.UserID=@UserID AND u.IsActive=1;
END
GO
IF OBJECT_ID(N'dbo.usp_User_GetForLogin',N'P') IS NULL EXEC(N'CREATE PROCEDURE dbo.usp_User_GetForLogin AS RETURN 0;');
GO
ALTER PROCEDURE dbo.usp_User_GetForLogin
  @Email NVARCHAR(150)
AS
BEGIN
  SET NOCOUNT ON; SET XACT_ABORT ON;
  SELECT UserID,PasswordHash,PasswordSalt,PasswordIterations,LockoutEnd,IsActive,
  CAST(CASE WHEN LockoutEnd>SYSDATETIME() THEN 1 ELSE 0 END AS BIT) AS IsLocked
  FROM dbo.Users WHERE Email=@Email;
END
GO
IF OBJECT_ID(N'dbo.usp_User_UpdateLoginResult',N'P') IS NULL EXEC(N'CREATE PROCEDURE dbo.usp_User_UpdateLoginResult AS RETURN 0;');
GO
ALTER PROCEDURE dbo.usp_User_UpdateLoginResult
  @UserID INT, @Success BIT
AS
BEGIN
  SET NOCOUNT ON; SET XACT_ABORT ON;
  IF @Success=1
    UPDATE dbo.Users SET FailedLoginCount=0,LockoutEnd=NULL,LastLoginDate=SYSDATETIME(),UpdatedDate=SYSDATETIME() WHERE UserID=@UserID;
  ELSE
    -- 5 failures = 15 minute lock
    UPDATE dbo.Users SET FailedLoginCount=CASE WHEN FailedLoginCount>=4 THEN 0 ELSE FailedLoginCount+1 END,
      LockoutEnd=CASE WHEN FailedLoginCount>=4 THEN DATEADD(MINUTE,15,SYSDATETIME()) ELSE LockoutEnd END,
      UpdatedDate=SYSDATETIME() WHERE UserID=@UserID;
END
GO
IF OBJECT_ID(N'dbo.usp_User_RegisterCustomer',N'P') IS NULL EXEC(N'CREATE PROCEDURE dbo.usp_User_RegisterCustomer AS RETURN 0;');
GO
ALTER PROCEDURE dbo.usp_User_RegisterCustomer
  @FullName NVARCHAR(100), @Email NVARCHAR(150), @Mobile VARCHAR(20)=NULL, @Hash VARBINARY(64), @Salt VARBINARY(32), @Iterations INT
AS
BEGIN
  SET NOCOUNT ON; SET XACT_ABORT ON;
  BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Users(FullName,Email,Mobile,PasswordHash,PasswordSalt,PasswordIterations)
    VALUES(@FullName,@Email,@Mobile,@Hash,@Salt,@Iterations);
    DECLARE @ID INT=SCOPE_IDENTITY();
    INSERT dbo.UserRoles(UserID,RoleID) SELECT @ID,RoleID FROM dbo.Roles WHERE RoleName=N'Customer';
    IF @@ROWCOUNT<>1 THROW 50001,'Role missing. Run 03_Seed.sql.',1;
    INSERT dbo.Customers(UserID) VALUES(@ID);
    SELECT @ID;
    COMMIT TRANSACTION;
  END TRY
  BEGIN CATCH
    IF @@TRANCOUNT>0 ROLLBACK TRANSACTION;
    THROW;
  END CATCH
END
GO
IF OBJECT_ID(N'dbo.usp_User_CreateSuperAdmin',N'P') IS NULL EXEC(N'CREATE PROCEDURE dbo.usp_User_CreateSuperAdmin AS RETURN 0;');
GO
ALTER PROCEDURE dbo.usp_User_CreateSuperAdmin
  @FullName NVARCHAR(100), @Email NVARCHAR(150), @Mobile VARCHAR(20)=NULL, @Hash VARBINARY(64), @Salt VARBINARY(32), @Iterations INT
AS
BEGIN
  SET NOCOUNT ON; SET XACT_ABORT ON;
  BEGIN TRY
    BEGIN TRANSACTION;
    IF EXISTS(SELECT 1 FROM dbo.UserRoles ur WITH(UPDLOCK,HOLDLOCK) JOIN dbo.Roles r ON r.RoleID=ur.RoleID WHERE r.RoleName=N'SuperAdmin')
      THROW 50002,'Super Admin already exists.',1;
    INSERT dbo.Users(FullName,Email,Mobile,PasswordHash,PasswordSalt,PasswordIterations)
    VALUES(@FullName,@Email,@Mobile,@Hash,@Salt,@Iterations);
    DECLARE @ID INT=SCOPE_IDENTITY();
    INSERT dbo.UserRoles(UserID,RoleID) SELECT @ID,RoleID FROM dbo.Roles WHERE RoleName=N'SuperAdmin';
    IF @@ROWCOUNT<>1 THROW 50001,'Role missing. Run 03_Seed.sql.',1;
    SELECT @ID;
    COMMIT TRANSACTION;
  END TRY
  BEGIN CATCH
    IF @@TRANCOUNT>0 ROLLBACK TRANSACTION;
    THROW;
  END CATCH
END
GO

USE ECommerceDB;
GO
SET ANSI_NULLS ON; SET QUOTED_IDENTIFIER ON;
GO
IF OBJECT_ID(N'dbo.usp_User_RegisterSeller',N'P') IS NULL EXEC(N'CREATE PROCEDURE dbo.usp_User_RegisterSeller AS RETURN 0;');
GO
ALTER PROCEDURE dbo.usp_User_RegisterSeller
  @FullName NVARCHAR(100), @Email NVARCHAR(150), @Mobile VARCHAR(20), @Hash VARBINARY(64), @Salt VARBINARY(32), @Iterations INT,
  @StoreName NVARCHAR(150), @Address NVARCHAR(300)
AS
BEGIN
  SET NOCOUNT ON; SET XACT_ABORT ON;
  BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Users(FullName,Email,Mobile,PasswordHash,PasswordSalt,PasswordIterations)
    VALUES(@FullName,@Email,@Mobile,@Hash,@Salt,@Iterations);
    DECLARE @ID INT=SCOPE_IDENTITY();
    INSERT dbo.UserRoles(UserID,RoleID) SELECT @ID,RoleID FROM dbo.Roles WHERE RoleName=N'Seller';
    IF @@ROWCOUNT<>1 THROW 50001,'Role missing.',1;
    INSERT dbo.Sellers(UserID,StoreName,StoreSlug,Address)
    VALUES(@ID,@StoreName,N'store-'+CAST(@ID AS NVARCHAR(12)),@Address);
    COMMIT TRANSACTION;
  END TRY
  BEGIN CATCH
    IF @@TRANCOUNT>0 ROLLBACK TRANSACTION;
    THROW;
  END CATCH
END
GO
IF OBJECT_ID(N'dbo.usp_Seller_Get',N'P') IS NULL EXEC(N'CREATE PROCEDURE dbo.usp_Seller_Get AS RETURN 0;');
GO
ALTER PROCEDURE dbo.usp_Seller_Get
  @UserID INT
AS
BEGIN
  SET NOCOUNT ON; SET XACT_ABORT ON;
  SELECT StoreName,Address,ApprovalStatus FROM dbo.Sellers WHERE UserID=@UserID;
END
GO
IF OBJECT_ID(N'dbo.usp_Seller_List',N'P') IS NULL EXEC(N'CREATE PROCEDURE dbo.usp_Seller_List AS RETURN 0;');
GO
ALTER PROCEDURE dbo.usp_Seller_List
  
AS
BEGIN
  SET NOCOUNT ON; SET XACT_ABORT ON;
  SELECT s.SellerID,s.StoreName,u.FullName,u.Mobile,s.Address,
    CASE s.ApprovalStatus WHEN 0 THEN 'Pending' WHEN 1 THEN 'Approved' ELSE 'Rejected' END AS Status
  FROM dbo.Sellers s JOIN dbo.Users u ON u.UserID=s.UserID ORDER BY s.ApprovalStatus,s.CreatedDate DESC;
END
GO
IF OBJECT_ID(N'dbo.usp_Seller_Approve',N'P') IS NULL EXEC(N'CREATE PROCEDURE dbo.usp_Seller_Approve AS RETURN 0;');
GO
ALTER PROCEDURE dbo.usp_Seller_Approve
  @SellerID INT, @Status TINYINT, @AdminID INT
AS
BEGIN
  SET NOCOUNT ON; SET XACT_ABORT ON;
  BEGIN TRY
    BEGIN TRANSACTION;
    IF @Status NOT IN(1,2) OR NOT EXISTS(SELECT 1 FROM dbo.UserRoles ur JOIN dbo.Roles r ON r.RoleID=ur.RoleID
        WHERE ur.UserID=@AdminID AND r.RoleName IN(N'SuperAdmin',N'Admin'))
      THROW 50003,'Not allowed.',1;
    UPDATE dbo.Sellers SET ApprovalStatus=@Status,ApprovedBy=@AdminID,ApprovedDate=SYSDATETIME(),UpdatedDate=SYSDATETIME() WHERE SellerID=@SellerID;
    IF @@ROWCOUNT=1
      INSERT dbo.AuditLogs(UserID,Action,TableName,RecordID,NewValue)
      VALUES(@AdminID,N'SellerApproval',N'Sellers',@SellerID,CAST(@Status AS NVARCHAR(3)));
    COMMIT TRANSACTION;
  END TRY
  BEGIN CATCH
    IF @@TRANCOUNT>0 ROLLBACK TRANSACTION;
    THROW;
  END CATCH
END
GO

USE ECommerceDB;
GO
SET ANSI_NULLS ON; SET QUOTED_IDENTIFIER ON;
GO
INSERT dbo.Categories(CategoryName,Slug) SELECT v.n,v.s FROM (VALUES(N'Fashion','fashion'),(N'Electronics','electronics'),(N'Grocery','grocery'),(N'Others','others'))v(n,s) WHERE NOT EXISTS(SELECT 1 FROM dbo.Categories c WHERE c.Slug=v.s);
GO
IF OBJECT_ID(N'dbo.usp_Category_List',N'P') IS NULL EXEC(N'CREATE PROCEDURE dbo.usp_Category_List AS RETURN 0;');
GO
ALTER PROCEDURE dbo.usp_Category_List 
AS
BEGIN
SET NOCOUNT ON; SET XACT_ABORT ON;
SELECT CategoryID,CategoryName FROM dbo.Categories WHERE IsActive=1 ORDER BY SortOrder,CategoryName;
END
GO
IF OBJECT_ID(N'dbo.usp_Product_Save',N'P') IS NULL EXEC(N'CREATE PROCEDURE dbo.usp_Product_Save AS RETURN 0;');
GO
ALTER PROCEDURE dbo.usp_Product_Save @UserID INT,@Name NVARCHAR(200),@CategoryID INT,@Price DECIMAL(18,2),@Qty INT,@Description NVARCHAR(MAX),@Image NVARCHAR(260)
AS
BEGIN
SET NOCOUNT ON; SET XACT_ABORT ON;
BEGIN TRY
BEGIN TRAN;
DECLARE @S INT=(SELECT SellerID FROM dbo.Sellers WHERE UserID=@UserID AND ApprovalStatus=1 AND IsActive=1);
IF @S IS NULL THROW 50010,'Your store is not approved.',1;
IF @Price<=0 OR @Qty<0 THROW 50011,'Invalid price or stock.',1;
INSERT dbo.Products(ProductCode,ProductName,CategoryID,SellerID,Description,PurchasePrice,SalePrice,StockQty)
VALUES(LEFT(REPLACE(CONVERT(VARCHAR(36),NEWID()),'-',''),30),@Name,@CategoryID,@S,@Description,0,@Price,@Qty);
DECLARE @P INT=SCOPE_IDENTITY();
INSERT dbo.ProductVariants(ProductID,SKU,IsDefault) VALUES(@P,'SKU-'+CAST(@P AS VARCHAR(12)),1);
INSERT dbo.ProductStock(VariantID,Quantity) VALUES(SCOPE_IDENTITY(),@Qty);
INSERT dbo.ProductImages(ProductID,ImagePath,IsMain) VALUES(@P,@Image,1);
COMMIT;
END TRY
BEGIN CATCH
IF @@TRANCOUNT>0 ROLLBACK;
THROW;
END CATCH
END
GO
IF OBJECT_ID(N'dbo.usp_Product_ListSeller',N'P') IS NULL EXEC(N'CREATE PROCEDURE dbo.usp_Product_ListSeller AS RETURN 0;');
GO
ALTER PROCEDURE dbo.usp_Product_ListSeller @UserID INT
AS
BEGIN
SET NOCOUNT ON; SET XACT_ABORT ON;
SELECT p.ProductName,p.SalePrice,p.StockQty,CASE p.ApprovalStatus WHEN 1 THEN 'Approved' WHEN 2 THEN 'Rejected' ELSE 'Pending' END AS Status FROM dbo.Products p JOIN dbo.Sellers s ON s.SellerID=p.SellerID WHERE s.UserID=@UserID ORDER BY p.ProductID DESC;
END
GO
IF OBJECT_ID(N'dbo.usp_Product_ListPending',N'P') IS NULL EXEC(N'CREATE PROCEDURE dbo.usp_Product_ListPending AS RETURN 0;');
GO
ALTER PROCEDURE dbo.usp_Product_ListPending 
AS
BEGIN
SET NOCOUNT ON; SET XACT_ABORT ON;
SELECT p.ProductID,p.ProductName,s.StoreName,p.SalePrice,i.ImagePath FROM dbo.Products p JOIN dbo.Sellers s ON s.SellerID=p.SellerID LEFT JOIN dbo.ProductImages i ON i.ProductID=p.ProductID AND i.IsMain=1 WHERE p.ApprovalStatus=0;
END
GO
IF OBJECT_ID(N'dbo.usp_Product_Approve',N'P') IS NULL EXEC(N'CREATE PROCEDURE dbo.usp_Product_Approve AS RETURN 0;');
GO
ALTER PROCEDURE dbo.usp_Product_Approve @ProductID INT,@Status TINYINT,@AdminID INT
AS
BEGIN
SET NOCOUNT ON; SET XACT_ABORT ON;
UPDATE dbo.Products SET ApprovalStatus=@Status,IsApproved=CASE WHEN @Status=1 THEN 1 ELSE 0 END,ApprovedBy=@AdminID,UpdatedDate=SYSDATETIME() WHERE ProductID=@ProductID AND @Status IN(1,2);
END
GO
IF OBJECT_ID(N'dbo.usp_Shop_ProductSearch',N'P') IS NULL EXEC(N'CREATE PROCEDURE dbo.usp_Shop_ProductSearch AS RETURN 0;');
GO
ALTER PROCEDURE dbo.usp_Shop_ProductSearch @Q NVARCHAR(100)
AS
BEGIN
SET NOCOUNT ON; SET XACT_ABORT ON;
SELECT TOP 60 v.VariantID,p.ProductName,p.SalePrice,p.StockQty,p.Description,i.ImagePath FROM dbo.Products p JOIN dbo.ProductVariants v ON v.ProductID=p.ProductID AND v.IsDefault=1 LEFT JOIN dbo.ProductImages i ON i.ProductID=p.ProductID AND i.IsMain=1 WHERE p.IsApproved=1 AND p.IsActive=1 AND (p.SellerID IS NULL OR EXISTS(SELECT 1 FROM dbo.Sellers s WHERE s.SellerID=p.SellerID AND s.ApprovalStatus=1 AND s.IsActive=1)) AND CHARINDEX(@Q,p.ProductName)+CASE WHEN @Q=N'' THEN 1 ELSE 0 END>0 ORDER BY p.ProductID DESC;
END
GO
IF OBJECT_ID(N'dbo.usp_Cart_Change',N'P') IS NULL EXEC(N'CREATE PROCEDURE dbo.usp_Cart_Change AS RETURN 0;');
GO
ALTER PROCEDURE dbo.usp_Cart_Change @UserID INT,@VariantID INT,@Delta INT
AS
BEGIN
SET NOCOUNT ON; SET XACT_ABORT ON;
BEGIN TRY
BEGIN TRAN;
DECLARE @C INT=(SELECT CustomerID FROM dbo.Customers WHERE UserID=@UserID), @Cart INT;
IF @C IS NULL THROW 50020,'Customer account required.',1;
SELECT @Cart=CartID FROM dbo.ShoppingCart WITH(UPDLOCK,HOLDLOCK) WHERE CustomerID=@C;
IF @Cart IS NULL BEGIN INSERT dbo.ShoppingCart(CustomerID) VALUES(@C); SET @Cart=SCOPE_IDENTITY(); END
DECLARE @N INT=ISNULL((SELECT Quantity FROM dbo.CartDetails WHERE CartID=@Cart AND VariantID=@VariantID),0)+@Delta;
IF @N<=0 DELETE dbo.CartDetails WHERE CartID=@Cart AND VariantID=@VariantID;
ELSE BEGIN
 IF @Delta>0 AND @N>ISNULL((SELECT Quantity FROM dbo.ProductStock WHERE VariantID=@VariantID),0) THROW 50021,'Not enough stock.',1;
 UPDATE dbo.CartDetails SET Quantity=@N WHERE CartID=@Cart AND VariantID=@VariantID;
 IF @@ROWCOUNT=0 INSERT dbo.CartDetails(CartID,VariantID,Quantity) VALUES(@Cart,@VariantID,@N);
END
COMMIT;
END TRY
BEGIN CATCH
IF @@TRANCOUNT>0 ROLLBACK;
THROW;
END CATCH
END
GO
IF OBJECT_ID(N'dbo.usp_Cart_Get',N'P') IS NULL EXEC(N'CREATE PROCEDURE dbo.usp_Cart_Get AS RETURN 0;');
GO
ALTER PROCEDURE dbo.usp_Cart_Get @UserID INT
AS
BEGIN
SET NOCOUNT ON; SET XACT_ABORT ON;
SELECT d.VariantID,p.ProductName,p.SalePrice,d.Quantity,p.SalePrice*d.Quantity AS LineTotal FROM dbo.Customers c JOIN dbo.ShoppingCart h ON h.CustomerID=c.CustomerID JOIN dbo.CartDetails d ON d.CartID=h.CartID JOIN dbo.ProductVariants v ON v.VariantID=d.VariantID JOIN dbo.Products p ON p.ProductID=v.ProductID WHERE c.UserID=@UserID;
END
GO
IF OBJECT_ID(N'dbo.usp_Order_Place',N'P') IS NULL EXEC(N'CREATE PROCEDURE dbo.usp_Order_Place AS RETURN 0;');
GO
ALTER PROCEDURE dbo.usp_Order_Place @UserID INT,@Name NVARCHAR(100),@Mobile VARCHAR(20),@Address NVARCHAR(300),@Area NVARCHAR(100),@District NVARCHAR(60),@Zone TINYINT
AS
BEGIN
SET NOCOUNT ON; SET XACT_ABORT ON;
BEGIN TRY
BEGIN TRAN;
DECLARE @C INT=(SELECT CustomerID FROM dbo.Customers WHERE UserID=@UserID);
DECLARE @L TABLE(V INT,P INT,S INT NULL,Code VARCHAR(30),N NVARCHAR(200),Price DECIMAL(18,2),Q INT);
INSERT @L SELECT v.VariantID,p.ProductID,p.SellerID,p.ProductCode,p.ProductName,p.SalePrice,d.Quantity
FROM dbo.ShoppingCart h WITH(UPDLOCK,HOLDLOCK) JOIN dbo.CartDetails d WITH(UPDLOCK,HOLDLOCK) ON d.CartID=h.CartID
JOIN dbo.ProductVariants v ON v.VariantID=d.VariantID JOIN dbo.Products p ON p.ProductID=v.ProductID WHERE h.CustomerID=@C AND p.IsApproved=1 AND p.IsActive=1 AND (p.SellerID IS NULL OR EXISTS(SELECT 1 FROM dbo.Sellers s WHERE s.SellerID=p.SellerID AND s.ApprovalStatus=1 AND s.IsActive=1));
IF NOT EXISTS(SELECT 1 FROM @L) OR (SELECT COUNT(*) FROM @L)<>(SELECT COUNT(*) FROM dbo.CartDetails d JOIN dbo.ShoppingCart h ON h.CartID=d.CartID WHERE h.CustomerID=@C)
 THROW 50030,'Cart is empty or has an unavailable product.',1;
UPDATE st SET Quantity=st.Quantity-l.Q FROM dbo.ProductStock st JOIN @L l ON l.V=st.VariantID WHERE st.Quantity>=l.Q;
IF @@ROWCOUNT<>(SELECT COUNT(*) FROM @L) THROW 50031,'Not enough stock.',1;
UPDATE p SET StockQty=p.StockQty-l.Q FROM dbo.Products p JOIN @L l ON l.P=p.ProductID;
DECLARE @M INT,@Charge DECIMAL(18,2);
SELECT TOP 1 @M=ShippingMethodID,@Charge=Charge FROM dbo.ShippingMethods WHERE ZoneType=@Zone AND IsActive=1;
IF @M IS NULL THROW 50032,'Delivery method not found.',1;
DECLARE @Sub DECIMAL(18,2)=(SELECT SUM(Price*Q) FROM @L);
DECLARE @Del DECIMAL(18,2)=@Charge*(SELECT COUNT(*) FROM (SELECT DISTINCT S FROM @L)x);
INSERT dbo.Orders(OrderNo,CustomerID,SubTotal,DeliveryCharge,GrandTotal,RecipientName,Mobile,AddressLine,Area,District)
VALUES(LEFT(REPLACE(CONVERT(VARCHAR(36),NEWID()),'-',''),20),@C,@Sub,@Del,@Sub+@Del,@Name,@Mobile,@Address,@Area,@District);
DECLARE @O INT=SCOPE_IDENTITY();
UPDATE dbo.Orders SET OrderNo='ORD'+CAST(100000+@O AS VARCHAR(12)) WHERE OrderID=@O;
INSERT dbo.OrderDetails(OrderID,ProductID,VariantID,ProductCode,ProductName,UnitPrice,Quantity,LineTotal) SELECT @O,P,V,Code,N,Price,Q,Price*Q FROM @L;
INSERT dbo.SellerOrders(OrderID,SellerID,SellerOrderNo,SubTotal,DeliveryCharge,TotalAmount,ShippingMethodID)
SELECT @O,S,'S'+CAST(@O AS VARCHAR(12))+'-'+CAST(ISNULL(S,0) AS VARCHAR(12)),SUM(Price*Q),@Charge,SUM(Price*Q)+@Charge,@M FROM @L GROUP BY S;
INSERT dbo.SellerOrderDetails(SellerOrderID,OrderDetailID,SellerEarning)
SELECT so.SellerOrderID,od.OrderDetailID,od.LineTotal FROM dbo.OrderDetails od JOIN @L l ON l.V=od.VariantID
JOIN dbo.SellerOrders so ON so.OrderID=od.OrderID AND ISNULL(so.SellerID,0)=ISNULL(l.S,0) WHERE od.OrderID=@O;
INSERT dbo.Payments(OrderID,PaymentMethod,Amount) VALUES(@O,1,@Sub+@Del);
INSERT dbo.OrderStatusHistory(OrderID,NewStatus,ChangedBy) VALUES(@O,1,@UserID);
DELETE d FROM dbo.CartDetails d JOIN dbo.ShoppingCart h ON h.CartID=d.CartID WHERE h.CustomerID=@C;
COMMIT;
END TRY
BEGIN CATCH
IF @@TRANCOUNT>0 ROLLBACK;
THROW;
END CATCH
END
GO
IF OBJECT_ID(N'dbo.usp_Order_ListCustomer',N'P') IS NULL EXEC(N'CREATE PROCEDURE dbo.usp_Order_ListCustomer AS RETURN 0;');
GO
ALTER PROCEDURE dbo.usp_Order_ListCustomer @UserID INT
AS
BEGIN
SET NOCOUNT ON; SET XACT_ABORT ON;
SELECT o.OrderNo,o.CreatedDate,o.GrandTotal,CASE o.OrderStatus WHEN 1 THEN 'Pending' WHEN 2 THEN 'Confirmed' WHEN 3 THEN 'Processing' WHEN 4 THEN 'Ready to Ship' WHEN 5 THEN 'Shipped' WHEN 6 THEN 'Delivered' ELSE 'Cancelled' END AS Status FROM dbo.Orders o JOIN dbo.Customers c ON c.CustomerID=o.CustomerID WHERE c.UserID=@UserID ORDER BY o.OrderID DESC;
END
GO
IF OBJECT_ID(N'dbo.usp_SellerOrder_List',N'P') IS NULL EXEC(N'CREATE PROCEDURE dbo.usp_SellerOrder_List AS RETURN 0;');
GO
ALTER PROCEDURE dbo.usp_SellerOrder_List @UserID INT
AS
BEGIN
SET NOCOUNT ON; SET XACT_ABORT ON;
SELECT so.SellerOrderID,so.SellerOrderNo,o.RecipientName,o.Mobile,o.AddressLine+N', '+o.Area+N', '+o.District AS Address,so.TotalAmount,CASE so.OrderStatus WHEN 1 THEN 'Pending' WHEN 2 THEN 'Confirmed' WHEN 3 THEN 'Processing' WHEN 4 THEN 'Ready to Ship' WHEN 5 THEN 'Shipped' WHEN 6 THEN 'Delivered' ELSE 'Cancelled' END AS Status,STUFF((SELECT N', '+od.ProductName+N' x '+CAST(od.Quantity AS NVARCHAR(10)) FROM dbo.SellerOrderDetails d JOIN dbo.OrderDetails od ON od.OrderDetailID=d.OrderDetailID WHERE d.SellerOrderID=so.SellerOrderID FOR XML PATH(''),TYPE).value('.','NVARCHAR(MAX)'),1,2,N'') AS Items FROM dbo.SellerOrders so JOIN dbo.Sellers s ON s.SellerID=so.SellerID JOIN dbo.Orders o ON o.OrderID=so.OrderID WHERE s.UserID=@UserID ORDER BY so.SellerOrderID DESC;
END
GO
IF OBJECT_ID(N'dbo.usp_SellerOrder_ChangeStatus',N'P') IS NULL EXEC(N'CREATE PROCEDURE dbo.usp_SellerOrder_ChangeStatus AS RETURN 0;');
GO
ALTER PROCEDURE dbo.usp_SellerOrder_ChangeStatus @UserID INT,@SellerOrderID INT,@Cancel BIT
AS
BEGIN
SET NOCOUNT ON; SET XACT_ABORT ON;
BEGIN TRY
BEGIN TRAN;
DECLARE @O INT,@Old TINYINT,@New TINYINT;
SELECT @O=so.OrderID,@Old=so.OrderStatus FROM dbo.SellerOrders so WITH(UPDLOCK,HOLDLOCK) JOIN dbo.Sellers s ON s.SellerID=so.SellerID WHERE so.SellerOrderID=@SellerOrderID AND s.UserID=@UserID;
IF @O IS NULL OR (@Cancel=1 AND @Old>3) OR (@Cancel=0 AND @Old>5) THROW 50040,'This change is not allowed.',1;
SET @New=CASE WHEN @Cancel=1 THEN 7 ELSE @Old+1 END;
UPDATE dbo.Orders SET UpdatedDate=SYSDATETIME() WHERE OrderID=@O;
UPDATE dbo.SellerOrders SET OrderStatus=@New,UpdatedDate=SYSDATETIME() WHERE SellerOrderID=@SellerOrderID;
IF @Cancel=1
BEGIN
 UPDATE st SET Quantity=st.Quantity+od.Quantity FROM dbo.ProductStock st JOIN dbo.OrderDetails od ON od.VariantID=st.VariantID JOIN dbo.SellerOrderDetails d ON d.OrderDetailID=od.OrderDetailID WHERE d.SellerOrderID=@SellerOrderID;
 UPDATE p SET StockQty=p.StockQty+od.Quantity FROM dbo.Products p JOIN dbo.OrderDetails od ON od.ProductID=p.ProductID JOIN dbo.SellerOrderDetails d ON d.OrderDetailID=od.OrderDetailID WHERE d.SellerOrderID=@SellerOrderID;
END
UPDATE dbo.Orders SET OrderStatus=ISNULL((SELECT MIN(OrderStatus) FROM dbo.SellerOrders WHERE OrderID=@O AND OrderStatus<>7),7) WHERE OrderID=@O;
INSERT dbo.OrderStatusHistory(OrderID,SellerOrderID,PreviousStatus,NewStatus,ChangedBy) VALUES(@O,@SellerOrderID,@Old,@New,@UserID);
COMMIT;
END TRY
BEGIN CATCH
IF @@TRANCOUNT>0 ROLLBACK;
THROW;
END CATCH
END
GO
