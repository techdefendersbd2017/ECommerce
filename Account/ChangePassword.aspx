<%@ Page Title="Password পরিবর্তন" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="ChangePassword.aspx.cs" Inherits="ECommerce.Account.ChangePassword" %>
<asp:Content ContentPlaceHolderID="Main" runat="server">
<div class="mx-auto" style="max-width:420px">
<h3>Password পরিবর্তন</h3>
<asp:Label ID="lblMessage" runat="server" CssClass="d-block mb-2" EnableViewState="false" />
<asp:TextBox ID="txtOld" runat="server" TextMode="Password" CssClass="form-control mb-2" placeholder="বর্তমান password" />
<asp:TextBox ID="txtNew" runat="server" TextMode="Password" CssClass="form-control mb-2" placeholder="নতুন password (কমপক্ষে ৮ অক্ষর)" />
<asp:Button ID="btnSave" runat="server" Text="Save" CssClass="btn btn-success w-100" OnClick="btnSave_Click" />
</div>
</asp:Content>
