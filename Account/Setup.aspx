<%@ Page Title="Setup" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Setup.aspx.cs" Inherits="ECommerce.Account.Setup" %>
<asp:Content ContentPlaceHolderID="Main" runat="server">
<div class="mx-auto" style="max-width:420px">
  <h3 class="mb-3">Create Super Admin</h3>
  <asp:Label ID="lblMessage" runat="server" CssClass="d-block mb-3 text-danger" />
  <div class="mb-3">
    <label class="form-label">Setup key</label>
    <asp:TextBox ID="txtKey" runat="server" CssClass="form-control" TextMode="Password" />
    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtKey" ErrorMessage="Setup key is required." CssClass="text-danger" Display="Dynamic" />
  </div>
  <div class="mb-3">
    <label class="form-label">Name</label>
    <asp:TextBox ID="txtName" runat="server" CssClass="form-control" />
    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtName" ErrorMessage="Name is required." CssClass="text-danger" Display="Dynamic" />
  </div>
  <div class="mb-3">
    <label class="form-label">Email</label>
    <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" TextMode="Email" />
    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtEmail" ErrorMessage="Email is required." CssClass="text-danger" Display="Dynamic" />
  </div>
  <div class="mb-3">
    <label class="form-label">Mobile</label>
    <asp:TextBox ID="txtMobile" runat="server" CssClass="form-control" />
    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtMobile" ErrorMessage="Mobile is required." CssClass="text-danger" Display="Dynamic" />
  </div>
  <div class="mb-3">
    <label class="form-label">Password</label>
    <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control" TextMode="Password" />
    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtPassword" ErrorMessage="Password is required." CssClass="text-danger" Display="Dynamic" />
  </div>
  <asp:Button ID="btnSubmit" runat="server" Text="Create" CssClass="btn btn-primary w-100" OnClick="btnSubmit_Click" />
</div>
</asp:Content>
