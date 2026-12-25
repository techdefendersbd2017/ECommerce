using System;
using System.IO;
using System.Web.UI.WebControls;
using ECommerce.BusinessLogic;
using ECommerce.DataAccess;
using ECommerce.Helpers;

namespace ECommerce.Shop
{
    public partial class Products : BasePage
    {
        private int UserId { get { return int.Parse(User.Identity.Name); } }
        protected void Page_Load(object sender, EventArgs e) { if (!IsPostBack) Bind(); }
        private void Bind()
        {
            rptProducts.DataSource = ShopRepository.Query("dbo.usp_Shop_ProductSearch", "@Q", txtSearch.Text.Trim());
            rptProducts.DataBind();
        }
        protected void btnSearch_Click(object sender, EventArgs e) { Bind(); }

        protected void rptProducts_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            int variantId = Convert.ToInt32(e.CommandArgument);
            if (User.IsInRole("Customer"))
            {
                lblMessage.Text = ShopService.Run("dbo.usp_Cart_Change", "@UserID", UserId,
                    "@VariantID", variantId, "@Delta", 1) ?? "Cart-এ যোগ হয়েছে।";
                return;
            }
            GuestCart.Change(variantId, 1);
            lblMessage.Text = "Cart-এ যোগ হয়েছে।";
        }
    }
}
