<%@ Page Title="আমার পণ্য" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Products.aspx.cs" Inherits="ECommerce.Seller.Products" %>
<asp:Content ContentPlaceHolderID="Main" runat="server">
<h3>আমার পণ্য</h3>
<asp:Label ID="lblMessage" runat="server" CssClass="d-block mb-2 text-danger" EnableViewState="false" />
<asp:TextBox ID="txtName" runat="server" CssClass="form-control mb-2" placeholder="পণ্যের নাম" />
<asp:DropDownList ID="ddlCategory" runat="server" CssClass="form-select mb-2" DataValueField="CategoryID" DataTextField="CategoryName" />
<asp:TextBox ID="txtPrice" runat="server" CssClass="form-control mb-2" placeholder="দাম" TextMode="Number" />
<asp:TextBox ID="txtQty" runat="server" CssClass="form-control mb-2" placeholder="Stock" TextMode="Number" />
<asp:TextBox ID="txtDescription" runat="server" CssClass="form-control mb-2" placeholder="বিবরণ (Description)" TextMode="MultiLine" Rows="4" MaxLength="4000" />
<asp:TextBox ID="txtSpecification" runat="server" CssClass="form-control mb-2" placeholder="Specification" TextMode="MultiLine" Rows="4" MaxLength="4000" />
<asp:TextBox ID="txtWarranty" runat="server" CssClass="form-control mb-2" placeholder="Warranty (যেমন: ১ বছরের ওয়ারেন্টি)" MaxLength="500" />
<asp:FileUpload ID="fuImage" runat="server" CssClass="form-control mb-2" />
<asp:Button ID="btnSave" runat="server" Text="পণ্য জমা দিন" CssClass="btn btn-success mb-3" OnClick="btnSave_Click" />
<div class="table-responsive">
<asp:GridView ID="gvProducts" runat="server" CssClass="table" AutoGenerateColumns="false" EmptyDataText="কিছু পাওয়া যায়নি।">
<Columns>
<asp:BoundField DataField="ProductName" HeaderText="পণ্য" />
<asp:BoundField DataField="SalePrice" HeaderText="দাম" />
<asp:BoundField DataField="StockQty" HeaderText="Stock" />
<asp:BoundField DataField="Status" HeaderText="অবস্থা" />
<asp:HyperLinkField Text="বিস্তারিত ও Gallery" DataNavigateUrlFields="ProductID" DataNavigateUrlFormatString="~/Seller/ProductEdit.aspx?id={0}" />
</Columns>
</asp:GridView>
</div>
</asp:Content>
