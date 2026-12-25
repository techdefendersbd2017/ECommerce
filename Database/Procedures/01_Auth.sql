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
