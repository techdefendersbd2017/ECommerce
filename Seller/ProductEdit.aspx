<%@ Page Title="পণ্যের বিস্তারিত" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="ProductEdit.aspx.cs" Inherits="ECommerce.Seller.ProductEdit" %>
<asp:Content ContentPlaceHolderID="Main" runat="server">
<a runat="server" href="~/Seller/Products.aspx">← আমার পণ্য</a>
<h3><asp:Literal ID="litName" runat="server" Mode="Encode" /></h3>
<asp:Label ID="lblMessage" runat="server" CssClass="d-block mb-2 text-success fw-bold" EnableViewState="false" />
<asp:Panel ID="pnlForm" runat="server">
<label class="form-label fw-bold">Description</label>
<asp:TextBox ID="txtDescription" runat="server" TextMode="MultiLine" Rows="5" CssClass="form-control mb-3" placeholder="পণ্যের বিবরণ" />
<label class="form-label fw-bold">Specification</label>
<asp:TextBox ID="txtSpecification" runat="server" TextMode="MultiLine" Rows="5" CssClass="form-control mb-3" placeholder="প্রতি লাইনে একটি, যেমন: ক্ষমতা: 1.5 লিটার" />
<label class="form-label fw-bold">Warranty</label>
<asp:TextBox ID="txtWarranty" runat="server" TextMode="MultiLine" Rows="5" CssClass="form-control mb-3" placeholder="যেমন: ১ বছরের সার্ভিস ওয়ারেন্টি" />
<asp:Button ID="btnSave" runat="server" Text="Save" CssClass="btn btn-success mb-4" OnClick="btnSave_Click" />
<h5>Gallery (সর্বোচ্চ ৮টি ছবি)</h5>
<div class="row g-2 mb-2">
<asp:Repeater ID="rptImages" runat="server" OnItemCommand="rptImages_ItemCommand">
<ItemTemplate><div class="col-4 col-md-2 text-center"><img class="img-thumbnail product-img" src='<%#: ResolveUrl("~/Uploads/Products/" + Eval("ImagePath")) %>' alt="" />
<asp:LinkButton runat="server" CssClass="text-danger" CommandArgument='<%# Eval("ImageID") %>' Visible='<%# !(bool)Eval("IsMain") %>' OnClientClick="return confirm('ছবিটি মুছবেন?');">মুছুন</asp:LinkButton></div></ItemTemplate>
</asp:Repeater>
</div>
<asp:FileUpload ID="fuImages" runat="server" AllowMultiple="true" CssClass="form-control mb-2" />
<asp:Button ID="btnUpload" runat="server" Text="ছবি Upload করুন" CssClass="btn btn-dark" OnClick="btnUpload_Click" />
</asp:Panel>
</asp:Content>
