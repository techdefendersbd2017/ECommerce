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
