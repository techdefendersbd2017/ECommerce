using System;
using System.Linq;
using System.Data;
using ECommerce.DataAccess;
using ECommerce.Helpers;

namespace ECommerce
{
    public partial class _Default : BasePage
    {
        protected string Link(string label)
        {
            bool admin = User.IsInRole("Admin") || User.IsInRole("SuperAdmin");
            bool seller = User.IsInRole("Seller");
            string url;
            if (admin)
                url = "~/Admin/List.aspx?type=" + (label.Contains("Customer") ? "customers" : label == "Seller" ? "sellers"
                    : label.Contains("Stock") ? "stock" : label == "পণ্য" ? "products" : "orders");
            else if (seller)
                url = label == "আমার পণ্য" ? "~/Seller/Products.aspx" : "~/Seller/Orders.aspx";
            else
                url = label.Contains("Cart") ? "~/Shop/Cart.aspx" : "~/Account/MyOrders.aspx";
            return ResolveUrl(url);
        }

        protected string HrefAttribute(object value)
        {
            string link = value as string;
            if (string.IsNullOrEmpty(link)) return "";
            if (link.StartsWith("~/")) link = ResolveUrl(link);
            return "href=\"" + System.Web.HttpUtility.HtmlAttributeEncode(link) + "\"";
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            phDashboard.Visible = User.Identity.IsAuthenticated;
            lnkSell.Visible = !User.Identity.IsAuthenticated;
            phAdmin.Visible = User.IsInRole("Admin") || User.IsInRole("SuperAdmin");
            phSeller.Visible = User.IsInRole("Seller");
            phCustomer.Visible = User.IsInRole("Customer");
            phCommon.Visible = User.Identity.IsAuthenticated;
            if (User.Identity.IsAuthenticated)
            {
                rptStats.DataSource = ShopRepository.Query("dbo.usp_Dashboard_Get", "@UserID", int.Parse(User.Identity.Name));
                rptStats.DataBind();
            }
            DataTable banners = ShopRepository.Query("dbo.usp_Banner_List", "@ActiveOnly", true);
            if (banners.Rows.Count > 0)
            {
                phBanner.Visible = true;
                divHero.Visible = false;
                rptBanners.DataSource = banners;
                rptBanners.DataBind();
            }
            DataTable products = ShopRepository.Query("dbo.usp_Shop_ProductSearch", "@Q", "");
            lblEmpty.Visible = products.Rows.Count == 0;
            if (products.Rows.Count > 0)
            {
                rptProducts.DataSource = products.AsEnumerable().Take(8).CopyToDataTable();
                rptProducts.DataBind();
            }
        }
    }
}
