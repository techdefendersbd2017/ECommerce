<%@ Page Title="পণ্য" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Details.aspx.cs" Inherits="ECommerce.Shop.Details" %>
<asp:Content ContentPlaceHolderID="Main" runat="server">
<asp:Label ID="lblMessage" runat="server" CssClass="d-block text-danger" />
<asp:Panel ID="pnlProduct" runat="server">
<div class="row g-4 mb-4">
<div class="col-md-6"><img id="mainImage" class="img-fluid bg-white rounded" style="height:360px;width:100%;object-fit:contain" alt="" runat="server" ClientIDMode="Static" />
<div class="d-flex flex-wrap gap-2 mt-2">
<asp:Repeater ID="rptImages" runat="server">
<ItemTemplate><img class="img-thumbnail" style="width:72px;height:72px;object-fit:contain;cursor:pointer" src='<%#: ResolveUrl("~/Uploads/Products/" + Eval("ImagePath")) %>' onclick="document.getElementById('mainImage').src=this.src" alt="" /></ItemTemplate>
</asp:Repeater>
</div></div>
<div class="col-md-6"><h3><asp:Literal ID="litName" runat="server" Mode="Encode" /></h3>
<h4 class="price">৳<asp:Literal ID="litPrice" runat="server" /></h4>
<asp:HyperLink ID="lnkOrder" runat="server" CssClass="btn btn-success btn-lg" Text="অর্ডার করুন" /></div>
</div>
<ul class="nav nav-tabs">
<li class="nav-item"><button type="button" class="nav-link active" data-bs-toggle="tab" data-bs-target="#tab-d">Description</button></li>
<li class="nav-item"><button type="button" class="nav-link" data-bs-toggle="tab" data-bs-target="#tab-s">Specification</button></li>
<li class="nav-item"><button type="button" class="nav-link" data-bs-toggle="tab" data-bs-target="#tab-w">Warranty</button></li>
</ul>
<div class="tab-content">
<div class="tab-pane show active p-3 bg-white" id="tab-d" style="white-space:pre-line"><asp:Literal ID="litDescription" runat="server" Mode="Encode" /></div>
<div class="tab-pane p-3 bg-white" id="tab-s" style="white-space:pre-line"><asp:Literal ID="litSpecification" runat="server" Mode="Encode" /></div>
<div class="tab-pane p-3 bg-white" id="tab-w" style="white-space:pre-line"><asp:Literal ID="litWarranty" runat="server" Mode="Encode" /></div>
</div>
</asp:Panel>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</asp:Content>
