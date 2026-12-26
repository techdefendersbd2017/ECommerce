<%@ Page Title="Banner" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Banners.aspx.cs" Inherits="ECommerce.Admin.Banners" %>
<asp:Content ContentPlaceHolderID="Main" runat="server">
  <h3>ব্যানার ব্যবস্থাপনা</h3>
  <asp:Label ID="lblMessage" runat="server" CssClass="d-block fw-bold mb-2" EnableViewState="false" />
  <div class="card p-3 mb-4">
    <div class="row g-3">
      <div class="col-md-6"><label class="form-label">শিরোনাম</label>
        <asp:TextBox ID="txtTitle" runat="server" CssClass="form-control" MaxLength="150" /></div>
      <div class="col-md-4"><label class="form-label">লিংক (ঐচ্ছিক)</label>
        <asp:TextBox ID="txtLink" runat="server" CssClass="form-control" MaxLength="300" placeholder="~/Shop/Products.aspx" /></div>
      <div class="col-md-2"><label class="form-label">ক্রম</label>
        <asp:TextBox ID="txtSort" runat="server" CssClass="form-control" TextMode="Number" Text="0" /></div>
      <div class="col-12"><label class="form-label">ছবি (JPG/PNG, সর্বোচ্চ 2 MB, আদর্শ মাপ 1200×400)</label>
        <asp:FileUpload ID="fuBanner" runat="server" CssClass="form-control" accept=".jpg,.jpeg,.png" /></div>
      <div class="col-12"><asp:Button ID="btnUpload" runat="server" CssClass="btn btn-success" Text="আপলোড করুন" OnClick="btnUpload_Click" /></div>
    </div>
  </div>
  <div class="row g-3">
    <asp:Repeater ID="rptBanners" runat="server" OnItemCommand="rptBanners_ItemCommand">
      <ItemTemplate>
        <div class="col-md-4"><div class="card h-100">
          <img class="card-img-top" src='<%#: ResolveUrl("~/Uploads/Banners/" + Eval("ImagePath")) %>' alt='<%#: Eval("Title") %>' />
          <div class="card-body">
            <h6><%#: Eval("Title") %></h6>
            <div class="small text-muted mb-2">ক্রম: <%#: Eval("SortOrder") %> | <%# (bool)Eval("IsActive") ? "চালু" : "বন্ধ" %></div>
            <asp:LinkButton runat="server" CssClass="btn btn-sm btn-outline-secondary" CommandName="Toggle" CommandArgument='<%# Eval("BannerID") %>' Text='<%# (bool)Eval("IsActive") ? "বন্ধ করুন" : "চালু করুন" %>' />
            <asp:LinkButton runat="server" CssClass="btn btn-sm btn-outline-danger" CommandName="Delete" CommandArgument='<%# Eval("BannerID") %>' OnClientClick="return confirm('ব্যানারটি মুছবেন?');" Text="মুছুন" />
          </div>
        </div></div>
      </ItemTemplate>
    </asp:Repeater>
  </div>
</asp:Content>
