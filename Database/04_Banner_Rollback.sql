USE [nexaecommercedb]
GO
IF OBJECT_ID(N'dbo.usp_Banner_List', N'P') IS NOT NULL DROP PROCEDURE dbo.usp_Banner_List;
IF OBJECT_ID(N'dbo.usp_Banner_Add', N'P') IS NOT NULL DROP PROCEDURE dbo.usp_Banner_Add;
IF OBJECT_ID(N'dbo.usp_Banner_Toggle', N'P') IS NOT NULL DROP PROCEDURE dbo.usp_Banner_Toggle;
IF OBJECT_ID(N'dbo.usp_Banner_Delete', N'P') IS NOT NULL DROP PROCEDURE dbo.usp_Banner_Delete;
IF OBJECT_ID(N'dbo.Banners', N'U') IS NOT NULL DROP TABLE dbo.Banners;
GO
