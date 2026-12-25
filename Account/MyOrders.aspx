<%@ Page Title="আমার Order" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="MyOrders.aspx.cs" Inherits="ECommerce.Account.MyOrders" %>
<asp:Content ContentPlaceHolderID="Main" runat="server">
<h3>আমার Order</h3>
<asp:Label ID="lblMessage" runat="server" CssClass="d-block mb-2 text-danger" EnableViewState="false" />
<div class="table-responsive">
<asp:GridView ID="gvOrders" runat="server" CssClass="table" AutoGenerateColumns="false" EmptyDataText="কিছু পাওয়া যায়নি।">
<Columns>
<asp:BoundField DataField="OrderNo" HeaderText="Order" />
<asp:BoundField DataField="CreatedDate" HeaderText="তারিখ" />
<asp:BoundField DataField="GrandTotal" HeaderText="মোট" />
<asp:BoundField DataField="Status" HeaderText="অবস্থা" />
<asp:HyperLinkField Text="Invoice" DataNavigateUrlFields="OrderID" DataNavigateUrlFormatString="~/Shop/Invoice.aspx?o={0}" />
</Columns>
</asp:GridView>
</div>
</asp:Content>
