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
