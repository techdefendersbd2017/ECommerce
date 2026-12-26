<%@ Page Title="Home" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="ECommerce._Default" %>
<asp:Content ContentPlaceHolderID="Main" runat="server">
  <asp:PlaceHolder ID="phBanner" runat="server" Visible="false">
    <div id="homeBanner" class="carousel slide mb-4" data-bs-ride="carousel">
      <div class="carousel-inner rounded-4">
        <asp:Repeater ID="rptBanners" runat="server">
          <ItemTemplate>
            <div class='carousel-item <%# Container.ItemIndex == 0 ? "active" : "" %>'>
              <a <%# HrefAttribute(Eval("LinkUrl")) %>><img class="d-block w-100 banner-img" src='<%#: ResolveUrl("~/Uploads/Banners/" + Eval("ImagePath")) %>' alt='<%#: Eval("Title") %>' /></a>
            </div>
          </ItemTemplate>
        </asp:Repeater>
      </div>
      <button class="carousel-control-prev" type="button" data-bs-target="#homeBanner" data-bs-slide="prev"><span class="carousel-control-prev-icon"></span><span class="visually-hidden">আগের</span></button>
      <button class="carousel-control-next" type="button" data-bs-target="#homeBanner" data-bs-slide="next"><span class="carousel-control-next-icon"></span><span class="visually-hidden">পরের</span></button>
    </div>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
  </asp:PlaceHolder>
  <div class="hero" id="divHero" runat="server">
    <h1>সহজে কিনুন, সহজে বিক্রি করুন</h1>
    <p>Cash on Delivery সুবিধায় ঘরে বসে কেনাকাটা করুন।</p>
    <a class="btn btn-light me-2" runat="server" href="~/Shop/Products.aspx">কেনাকাটা করুন</a>
    <a class="btn btn-outline-light" runat="server" id="lnkSell" href="~/Account/SellerRegister.aspx">বিক্রেতা হোন</a>
  </div>
  <h4 class="section">মেনু</h4>
  <asp:PlaceHolder ID="phAdmin" runat="server">
    <div class="row g-3 mt-1">
      <div class="col-6 col-md-3"><a class="stat d-block h-100 text-decoration-none text-dark fw-bold" href='<%= ResolveUrl("~/Admin/Banners.aspx") %>'>ব্যানার আপলোড</a></div>
      <div class="col-6 col-md-3"><a class="stat d-block h-100 text-decoration-none text-dark fw-bold" href='<%= ResolveUrl("~/Admin/Sellers.aspx") %>'>Seller অনুমোদন</a></div>
      <div class="col-6 col-md-3"><a class="stat d-block h-100 text-decoration-none text-dark fw-bold" href='<%= ResolveUrl("~/Admin/Products.aspx") %>'>পণ্য অনুমোদন</a></div>
      <div class="col-6 col-md-3"><a class="stat d-block h-100 text-decoration-none text-dark fw-bold" href='<%= ResolveUrl("~/Admin/List.aspx?type=orders") %>'>সব Order</a></div>
      <div class="col-6 col-md-3"><a class="stat d-block h-100 text-decoration-none text-dark fw-bold" href='<%= ResolveUrl("~/Admin/List.aspx?type=customers") %>'>Customer তালিকা</a></div>
      <div class="col-6 col-md-3"><a class="stat d-block h-100 text-decoration-none text-dark fw-bold" href='<%= ResolveUrl("~/Admin/List.aspx?type=sellers") %>'>Seller তালিকা</a></div>
      <div class="col-6 col-md-3"><a class="stat d-block h-100 text-decoration-none text-dark fw-bold" href='<%= ResolveUrl("~/Admin/List.aspx?type=products") %>'>পণ্য তালিকা</a></div>
      <div class="col-6 col-md-3"><a class="stat d-block h-100 text-decoration-none text-dark fw-bold" href='<%= ResolveUrl("~/Admin/List.aspx?type=stock") %>'>কম Stock</a></div>
      <div class="col-6 col-md-3"><a class="stat d-block h-100 text-decoration-none text-dark fw-bold" href='<%= ResolveUrl("~/Admin/List.aspx?type=users") %>'>User তালিকা</a></div>
    </div>
  </asp:PlaceHolder>
  <asp:PlaceHolder ID="phSeller" runat="server">
    <div class="row g-3 mt-1">
      <div class="col-6 col-md-3"><a class="stat d-block h-100 text-decoration-none text-dark fw-bold" href='<%= ResolveUrl("~/Seller/Default.aspx") %>'>আমার দোকান</a></div>
      <div class="col-6 col-md-3"><a class="stat d-block h-100 text-decoration-none text-dark fw-bold" href='<%= ResolveUrl("~/Seller/Products.aspx") %>'>পণ্য যোগ ও তালিকা</a></div>
      <div class="col-6 col-md-3"><a class="stat d-block h-100 text-decoration-none text-dark fw-bold" href='<%= ResolveUrl("~/Seller/Orders.aspx") %>'>আমার বিক্রি</a></div>
    </div>
  </asp:PlaceHolder>
  <asp:PlaceHolder ID="phCustomer" runat="server">
    <div class="row g-3 mt-1">
      <div class="col-6 col-md-3"><a class="stat d-block h-100 text-decoration-none text-dark fw-bold" href='<%= ResolveUrl("~/Shop/Cart.aspx") %>'>আমার Cart</a></div>
      <div class="col-6 col-md-3"><a class="stat d-block h-100 text-decoration-none text-dark fw-bold" href='<%= ResolveUrl("~/Account/MyOrders.aspx") %>'>আমার Order</a></div>
    </div>
  </asp:PlaceHolder>
  <asp:PlaceHolder ID="phCommon" runat="server">
    <div class="row g-3 mt-1">
      <div class="col-6 col-md-3"><a class="stat d-block h-100 text-decoration-none text-dark fw-bold" href='<%= ResolveUrl("~/Shop/Products.aspx") %>'>সব পণ্য</a></div>
      <div class="col-6 col-md-3"><a class="stat d-block h-100 text-decoration-none text-dark fw-bold" href='<%= ResolveUrl("~/Account/ChangePassword.aspx") %>'>Password পরিবর্তন</a></div>
    </div>
  </asp:PlaceHolder>
  <asp:PlaceHolder ID="phDashboard" runat="server">
    <h4 class="section">ড্যাশবোর্ড</h4>
    <div class="row g-3">
      <asp:Repeater ID="rptStats" runat="server">
        <ItemTemplate>
          <div class="col-6 col-md-3"><a class="stat d-block text-decoration-none text-dark" href='<%# Link((string)Eval("Label")) %>'><span><%#: Eval("Label") %></span><strong><%#: Eval("Value") %></strong></a></div>
        </ItemTemplate>
      </asp:Repeater>
    </div>
  </asp:PlaceHolder>
  <h4 class="section">নতুন পণ্য</h4>
  <div class="row g-3">
    <asp:Repeater ID="rptProducts" runat="server">
      <ItemTemplate>
        <div class="col-6 col-md-3"><div class="card h-100">
          <img class="card-img-top product-img" src='<%#: ResolveUrl("~/Uploads/Products/" + Eval("ImagePath")) %>' alt="" />
          <div class="card-body"><h6><%#: Eval("ProductName") %></h6><a href='<%# ResolveUrl("~/Shop/Details.aspx?v=" + Eval("VariantID")) %>'>বিস্তারিত দেখুন</a><br /><strong class="price">৳<%#: Eval("SalePrice") %></strong><a class="btn btn-success w-100 mt-2" href='<%# ResolveUrl("~/Shop/Order.aspx?v=" + Eval("VariantID")) %>'>অর্ডার করুন</a></div>
        </div></div>
      </ItemTemplate>
    </asp:Repeater>
  </div>
  <asp:Label ID="lblEmpty" runat="server" CssClass="text-muted" Text="এখনো কোনো অনুমোদিত পণ্য নেই।" />
</asp:Content>
