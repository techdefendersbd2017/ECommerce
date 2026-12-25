<%@ Page Title="আমার বিক্রি" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Orders.aspx.cs" Inherits="ECommerce.Seller.Orders" %>
<asp:Content ContentPlaceHolderID="Main" runat="server">
<h3>আমার বিক্রি</h3>
<asp:Label ID="lblMessage" runat="server" CssClass="d-block mb-2 text-danger" EnableViewState="false" />
<div class="table-responsive">
<asp:GridView ID="gvOrders" runat="server" CssClass="table" AutoGenerateColumns="false" EmptyDataText="কিছু পাওয়া যায়নি।" DataKeyNames="SellerOrderID" OnRowCommand="Grid_RowCommand">
<Columns>
<asp:BoundField DataField="SellerOrderNo" HeaderText="Order" />
<asp:BoundField DataField="Items" HeaderText="পণ্য" />
<asp:BoundField DataField="RecipientName" HeaderText="ক্রেতা" />
<asp:BoundField DataField="Mobile" HeaderText="মোবাইল" />
<asp:BoundField DataField="Address" HeaderText="ঠিকানা" />
<asp:BoundField DataField="TotalAmount" HeaderText="মোট" />
<asp:BoundField DataField="Status" HeaderText="অবস্থা" />
<asp:ButtonField CommandName="Next" Text="পরের ধাপ" />
<asp:ButtonField CommandName="CancelOrder" Text="বাতিল" />
<asp:HyperLinkField Text="Invoice" DataNavigateUrlFields="OrderID" DataNavigateUrlFormatString="~/Shop/Invoice.aspx?o={0}" />
</Columns>
</asp:GridView>
</div>
</asp:Content>
