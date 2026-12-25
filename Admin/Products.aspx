<%@ Page Title="পণ্য অনুমোদন" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Products.aspx.cs" Inherits="ECommerce.Admin.Products" %>
<asp:Content ContentPlaceHolderID="Main" runat="server">
<h3>পণ্য অনুমোদন</h3>
<asp:Label ID="lblMessage" runat="server" CssClass="d-block mb-2 text-danger" EnableViewState="false" />
<div class="table-responsive">
<asp:GridView ID="gvProducts" runat="server" CssClass="table" AutoGenerateColumns="false" EmptyDataText="কিছু পাওয়া যায়নি।" DataKeyNames="ProductID" OnRowCommand="Grid_RowCommand">
<Columns>
<asp:BoundField DataField="ProductName" HeaderText="পণ্য" />
<asp:BoundField DataField="StoreName" HeaderText="দোকান" />
<asp:BoundField DataField="SalePrice" HeaderText="দাম" />
<asp:ImageField DataImageUrlField="ImagePath" DataImageUrlFormatString="~/Uploads/Products/{0}" ControlStyle-Width="80px" />
<asp:ButtonField CommandName="Approve" Text="Approve" />
<asp:ButtonField CommandName="Reject" Text="Reject" />
</Columns>
</asp:GridView>
</div>
</asp:Content>
