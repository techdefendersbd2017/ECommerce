<%@ Page Title="বিক্রেতা রেজিস্ট্রেশন" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="SellerRegister.aspx.cs" Inherits="ECommerce.Account.SellerRegister" %>
<asp:Content ContentPlaceHolderID="Main" runat="server">
<div class="mx-auto" style="max-width:420px">
  <h3>বিক্রেতা হিসেবে যোগ দিন</h3>
  <asp:Label ID="lblMessage" runat="server" CssClass="d-block mb-3 text-danger" />
  <label class="form-label">আপনার নাম</label>
  <asp:TextBox ID="txtName" runat="server" CssClass="form-control mb-3" />
  <label class="form-label">Email</label>
  <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control mb-3" TextMode="Email" />
  <label class="form-label">মোবাইল</label>
  <asp:TextBox ID="txtMobile" runat="server" CssClass="form-control mb-3" />
  <label class="form-label">Password</label>
  <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control mb-3" TextMode="Password" />
  <label class="form-label">দোকানের নাম</label>
  <asp:TextBox ID="txtStore" runat="server" CssClass="form-control mb-3" />
  <label class="form-label">ঠিকানা</label>
  <asp:TextBox ID="txtAddress" runat="server" CssClass="form-control mb-3" />
  <asp:Button ID="btnSubmit" runat="server" Text="আবেদন করুন" CssClass="btn btn-success w-100" OnClick="btnSubmit_Click" />
</div>
</asp:Content>
