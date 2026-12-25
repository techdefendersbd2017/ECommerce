<%@ Page Title="Login" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="ECommerce.Account.Login" %>
<asp:Content ContentPlaceHolderID="Main" runat="server">
<div class="mx-auto" style="max-width:420px">
  <h3 class="mb-3">Login</h3>
  <asp:Label ID="lblMessage" runat="server" CssClass="d-block mb-3 text-danger" />
  <div class="mb-3">
    <label class="form-label">Email</label>
    <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" TextMode="Email" />
    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtEmail" ErrorMessage="Email is required." CssClass="text-danger" Display="Dynamic" />
  </div>
  <div class="mb-3">
    <label class="form-label">Password</label>
    <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control" TextMode="Password" />
    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtPassword" ErrorMessage="Password is required." CssClass="text-danger" Display="Dynamic" />
  </div>
  <asp:Button ID="btnSubmit" runat="server" Text="Login" CssClass="btn btn-primary w-100" OnClick="btnSubmit_Click" />
</div>
</asp:Content>
