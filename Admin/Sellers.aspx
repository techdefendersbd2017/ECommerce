<%@ Page Title="Seller Approval" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Sellers.aspx.cs" Inherits="ECommerce.Admin.Sellers" %>
<asp:Content ContentPlaceHolderID="Main" runat="server">
<h3>Seller অনুমোদন</h3>
<div class="table-responsive">
  <asp:GridView ID="gvSellers" runat="server" CssClass="table" AutoGenerateColumns="false" DataKeyNames="SellerID" OnRowCommand="gvSellers_RowCommand" EmptyDataText="কোনো seller নেই।">
    <Columns>
      <asp:BoundField DataField="StoreName" HeaderText="দোকান" />
      <asp:BoundField DataField="FullName" HeaderText="নাম" />
      <asp:BoundField DataField="Mobile" HeaderText="মোবাইল" />
      <asp:BoundField DataField="Address" HeaderText="ঠিকানা" />
      <asp:BoundField DataField="Status" HeaderText="অবস্থা" />
      <asp:ButtonField CommandName="Approve" Text="Approve" />
      <asp:ButtonField CommandName="Reject" Text="Reject" />
    </Columns>
  </asp:GridView>
</div>
</asp:Content>
