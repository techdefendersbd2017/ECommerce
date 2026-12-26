USE [nexaecommercedb]
GO
IF OBJECT_ID(N'dbo.Banners', N'U') IS NULL
CREATE TABLE dbo.Banners(
  BannerID    INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Banners PRIMARY KEY,
  Title       NVARCHAR(150) NOT NULL,
  ImagePath   NVARCHAR(260) NOT NULL,
  LinkUrl     NVARCHAR(300) NULL,
  SortOrder   INT NOT NULL CONSTRAINT DF_Banners_SortOrder DEFAULT(0),
  IsActive    BIT NOT NULL CONSTRAINT DF_Banners_IsActive DEFAULT(1),
  CreatedBy   INT NOT NULL CONSTRAINT FK_Banners_Users REFERENCES dbo.Users(UserID),
  CreatedDate DATETIME2 NOT NULL CONSTRAINT DF_Banners_CreatedDate DEFAULT(SYSDATETIME())
);
GO
IF OBJECT_ID(N'dbo.usp_Banner_List', N'P') IS NOT NULL DROP PROCEDURE dbo.usp_Banner_List;
GO
CREATE PROCEDURE dbo.usp_Banner_List @ActiveOnly BIT
AS
BEGIN
  SET NOCOUNT ON;
  SELECT BannerID,Title,ImagePath,LinkUrl,SortOrder,IsActive
  FROM dbo.Banners WHERE @ActiveOnly=0 OR IsActive=1
  ORDER BY SortOrder,BannerID DESC;
END
GO
IF OBJECT_ID(N'dbo.usp_Banner_Add', N'P') IS NOT NULL DROP PROCEDURE dbo.usp_Banner_Add;
GO
CREATE PROCEDURE dbo.usp_Banner_Add @AdminID INT,@Title NVARCHAR(150),@Image NVARCHAR(260),@LinkUrl NVARCHAR(300),@SortOrder INT
AS
BEGIN
  SET NOCOUNT ON; SET XACT_ABORT ON;
  IF NOT EXISTS(SELECT 1 FROM dbo.UserRoles ur JOIN dbo.Roles r ON r.RoleID=ur.RoleID
      WHERE ur.UserID=@AdminID AND r.RoleName IN(N'SuperAdmin',N'Admin'))
    THROW 50003,'Not allowed.',1;
  INSERT dbo.Banners(Title,ImagePath,LinkUrl,SortOrder,CreatedBy)
  VALUES(@Title,@Image,NULLIF(@LinkUrl,N''),@SortOrder,@AdminID);
END
GO
IF OBJECT_ID(N'dbo.usp_Banner_Toggle', N'P') IS NOT NULL DROP PROCEDURE dbo.usp_Banner_Toggle;
GO
CREATE PROCEDURE dbo.usp_Banner_Toggle @AdminID INT,@BannerID INT
AS
BEGIN
  SET NOCOUNT ON; SET XACT_ABORT ON;
  IF NOT EXISTS(SELECT 1 FROM dbo.UserRoles ur JOIN dbo.Roles r ON r.RoleID=ur.RoleID
      WHERE ur.UserID=@AdminID AND r.RoleName IN(N'SuperAdmin',N'Admin'))
    THROW 50003,'Not allowed.',1;
  UPDATE dbo.Banners SET IsActive=CASE WHEN IsActive=1 THEN 0 ELSE 1 END WHERE BannerID=@BannerID;
END
GO
IF OBJECT_ID(N'dbo.usp_Banner_Delete', N'P') IS NOT NULL DROP PROCEDURE dbo.usp_Banner_Delete;
GO
CREATE PROCEDURE dbo.usp_Banner_Delete @AdminID INT,@BannerID INT
AS
BEGIN
  SET NOCOUNT ON; SET XACT_ABORT ON;
  IF NOT EXISTS(SELECT 1 FROM dbo.UserRoles ur JOIN dbo.Roles r ON r.RoleID=ur.RoleID
      WHERE ur.UserID=@AdminID AND r.RoleName IN(N'SuperAdmin',N'Admin'))
    THROW 50003,'Not allowed.',1;
  DELETE dbo.Banners OUTPUT deleted.ImagePath WHERE BannerID=@BannerID;
END
GO
