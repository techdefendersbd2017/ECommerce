<%@ Page Title="আমার Cart" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Cart.aspx.cs" Inherits="ECommerce.Shop.Cart" %>
<asp:Content ContentPlaceHolderID="Main" runat="server">
<h3>আমার Cart</h3>
<asp:Label ID="lblMessage" runat="server" CssClass="d-block mb-2 text-danger" EnableViewState="false" />
<div class="table-responsive">
<asp:GridView ID="gvCart" runat="server" CssClass="table" AutoGenerateColumns="false" EmptyDataText="কিছু পাওয়া যায়নি।" DataKeyNames="VariantID" OnRowCommand="Grid_RowCommand">
<Columns>
<asp:BoundField DataField="ProductName" HeaderText="পণ্য" />
<asp:BoundField DataField="SalePrice" HeaderText="দাম" />
<asp:BoundField DataField="Quantity" HeaderText="সংখ্যা" />
<asp:BoundField DataField="LineTotal" HeaderText="মোট" />
<asp:ButtonField CommandName="Plus" Text="+" />
<asp:ButtonField CommandName="Minus" Text="−" />
</Columns>
</asp:GridView>
</div>
<h5>ডেলিভারি ঠিকানা (Cash on Delivery)</h5>
<asp:TextBox ID="txtName" runat="server" CssClass="form-control mb-2" placeholder="নাম" />
<asp:TextBox ID="txtMobile" runat="server" CssClass="form-control mb-2" placeholder="মোবাইল" />
<asp:TextBox ID="txtAddress" runat="server" CssClass="form-control mb-2" placeholder="ঠিকানা" />
<asp:TextBox ID="txtArea" runat="server" CssClass="form-control mb-2" placeholder="এলাকা" />
<asp:TextBox ID="txtDistrict" runat="server" CssClass="form-control mb-2" placeholder="জেলা" />
<asp:DropDownList ID="ddlZone" runat="server" CssClass="form-select mb-2"><asp:ListItem Value="1" Text="ঢাকার ভেতরে" /><asp:ListItem Value="2" Text="ঢাকার বাইরে" /></asp:DropDownList>
<p class="small">প্রতিটি বিক্রেতার জন্য আলাদা delivery charge যোগ হবে।</p>
<asp:Button ID="btnOrder" runat="server" Text="Order করুন" CssClass="btn btn-success w-100" OnClick="btnOrder_Click" />
</asp:Content>
