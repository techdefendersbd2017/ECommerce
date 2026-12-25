<%@ Page Title="Invoice" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Invoice.aspx.cs" Inherits="ECommerce.Shop.Invoice" %>
<asp:Content ContentPlaceHolderID="Main" runat="server">
<style>
  .invoice { background:#fff; padding:28px; margin-bottom:20px; border:1px solid #ddd; }
  @media print { nav, .no-print { display:none !important; } body { background:#fff; } .invoice { border:0; page-break-after:always; } .invoice:last-child { page-break-after:auto; } }
</style>
<button type="button" class="btn btn-success mb-3 no-print" onclick="window.print()">Invoice প্রিন্ট করুন</button>
<asp:Label ID="lblMessage" runat="server" CssClass="d-block text-danger" />
<asp:Repeater ID="rptInvoices" runat="server">
<ItemTemplate>
<div class="invoice">
  <div class="d-flex justify-content-between">
    <h3>INVOICE</h3>
    <div class="text-end">নং: <strong><%#: Eval("Head.SellerOrderNo") %></strong><br />অর্ডার: <%#: Eval("Head.OrderNo") %><br />তারিখ: <%#: Eval("Head.CreatedDate", "{0:dd-MM-yyyy hh:mm tt}") %></div>
  </div>
  <h5 class="text-danger"><%#: (bool)Eval("Head.IsCancelled") ? "বাতিল করা অর্ডার" : "" %></h5>
  <div class="row my-3">
    <div class="col-6"><strong>বিক্রেতা</strong><br /><%#: Eval("Head.StoreName") %><br /><%#: Eval("Head.SellerName") %><br /><%#: Eval("Head.SellerMobile") %><br /><%#: Eval("Head.SellerEmail") %><br /><%#: Eval("Head.SellerAddress") %></div>
    <div class="col-6"><strong>ক্রেতা</strong><br /><%#: Eval("Head.RecipientName") %><br /><%#: Eval("Head.Mobile") %><br /><%#: Eval("Head.AddressLine") %><br /><%#: Eval("Head.District") %></div>
  </div>
  <table class="table table-bordered">
    <thead><tr><th>পণ্য</th><th>দাম</th><th>সংখ্যা</th><th class="text-end">মোট</th></tr></thead>
    <tbody>
      <asp:Repeater runat="server" DataSource='<%# Eval("Lines") %>'>
        <ItemTemplate><tr><td><%#: Eval("ProductName") %></td><td>৳<%#: Eval("UnitPrice") %></td><td><%#: Eval("Quantity") %></td><td class="text-end">৳<%#: Eval("LineTotal") %></td></tr></ItemTemplate>
      </asp:Repeater>
    </tbody>
  </table>
  <div class="text-end">পণ্যের দাম: ৳<%#: Eval("Head.SubTotal") %><br />ডেলিভারি: ৳<%#: Eval("Head.DeliveryCharge") %><br /><h5>সর্বমোট: ৳<%#: Eval("Head.TotalAmount") %></h5>পেমেন্ট: Cash on Delivery</div>
  <div class="d-flex justify-content-between mt-5"><span>ক্রেতার স্বাক্ষর</span><span>বিক্রেতার স্বাক্ষর</span></div>
</div>
</ItemTemplate>
</asp:Repeater>
</asp:Content>
