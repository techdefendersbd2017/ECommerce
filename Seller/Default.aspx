<%@ Page Title="Seller Panel" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="ECommerce.Seller.Default" %>
<asp:Content ContentPlaceHolderID="Main" runat="server">
<h3><asp:Literal ID="litStore" runat="server" Mode="Encode" /></h3>
<asp:Label ID="lblStatus" runat="server" CssClass="alert alert-info d-block" />
</asp:Content>
