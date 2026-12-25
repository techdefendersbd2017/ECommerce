<%@ Page Title="অর্ডার করুন" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Order.aspx.cs" Inherits="ECommerce.Shop.Order" %>
<asp:Content ContentPlaceHolderID="Main" runat="server">
<div class="mx-auto" style="max-width:440px">
  <asp:Label ID="lblMessage" runat="server" CssClass="d-block mb-3 fw-bold" EnableViewState="false" />
  <asp:HyperLink ID="lnkInvoice" runat="server" CssClass="btn btn-success w-100 mb-3" Visible="false">Invoice দেখুন ও প্রিন্ট করুন</asp:HyperLink>
  <asp:Panel ID="pnlForm" runat="server" DefaultButton="btnOrder">
    <h4><asp:Literal ID="litName" runat="server" Mode="Encode" /></h4>
    <p class="price">৳<asp:Literal ID="litPrice" runat="server" /></p>
    <label class="form-label">কয়টি নেবেন?</label>
    <asp:TextBox ID="txtQty" runat="server" TextMode="Number" Text="1" CssClass="form-control mb-2" />
    <asp:TextBox ID="txtName" runat="server" CssClass="form-control mb-2" placeholder="আপনার নাম" MaxLength="100" />
    <asp:TextBox ID="txtMobile" runat="server" CssClass="form-control mb-2" placeholder="মোবাইল (01XXXXXXXXX)" MaxLength="11" />
    <asp:TextBox ID="txtAddress" runat="server" TextMode="MultiLine" CssClass="form-control mb-2" placeholder="পুরো ঠিকানা" />
    <asp:DropDownList ID="ddlZone" runat="server" CssClass="form-select mb-3" DataValueField="ZoneType" DataTextField="Label" />
    <asp:Button ID="btnOrder" runat="server" Text="অর্ডার Confirm করুন" CssClass="btn btn-success btn-lg w-100" OnClick="btnOrder_Click" />
    <p class="text-muted mt-2 text-center">পণ্য হাতে পেয়ে টাকা দিবেন।</p>
  </asp:Panel>
  <a runat="server" href="~/Shop/Products.aspx">← আরো পণ্য দেখুন</a>
</div>
</asp:Content>
