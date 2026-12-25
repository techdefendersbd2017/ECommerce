<%@ Page Title="পণ্য" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Products.aspx.cs" Inherits="ECommerce.Shop.Products" %>
<asp:Content ContentPlaceHolderID="Main" runat="server">
<h3>পণ্য</h3>
<asp:Label ID="lblMessage" runat="server" CssClass="d-block mb-2 text-danger" EnableViewState="false" />
<div class="input-group mb-3"><asp:TextBox ID="txtSearch" runat="server" CssClass="form-control" placeholder="পণ্য খুঁজুন" MaxLength="100" /><asp:Button ID="btnSearch" runat="server" Text="খুঁজুন" CssClass="btn btn-dark" OnClick="btnSearch_Click" /></div>
<div class="row g-3">
<asp:Repeater ID="rptProducts" runat="server" OnItemCommand="rptProducts_ItemCommand">
<ItemTemplate>
<div class="col-6 col-md-3"><div class="card h-100">
<img class="card-img-top" style="height:160px;object-fit:contain" src='<%#: ResolveUrl("~/Uploads/Products/" + Eval("ImagePath")) %>' alt="" />
<div class="card-body"><h6><%#: Eval("ProductName") %></h6><a href='<%# ResolveUrl("~/Shop/Details.aspx?v=" + Eval("VariantID")) %>'>বিস্তারিত দেখুন</a><p class="small"><%#: Eval("Description") %></p><strong>৳<%#: Eval("SalePrice") %></strong><br />
<asp:LinkButton runat="server" Visible='<%# User.IsInRole("Customer") %>' CssClass="btn btn-sm btn-primary mt-2" CommandArgument='<%# Eval("VariantID") %>' Enabled='<%# (int)Eval("StockQty") > 0 %>'>Cart-এ নিন</asp:LinkButton>
<asp:PlaceHolder runat="server" Visible='<%# !User.IsInRole("Customer") %>'><a class="btn btn-success w-100 mt-2" href='<%# ResolveUrl("~/Shop/Order.aspx?v=" + Eval("VariantID")) %>'>অর্ডার করুন</a></asp:PlaceHolder>
</div></div></div>
</ItemTemplate>
</asp:Repeater>
</div>
</asp:Content>
