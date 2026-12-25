using System;
using System.Data;
using System.IO;
using System.Web.UI.WebControls;
using ECommerce.BusinessLogic;
using ECommerce.DataAccess;
using ECommerce.Helpers;

namespace ECommerce.Shop
{
    public partial class Details : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            int variantId;
            int.TryParse(Request.QueryString["v"], out variantId);
            DataTable t = ShopRepository.Query("dbo.usp_Shop_ProductDetails", "@VariantID", variantId);
            if (t.Rows.Count == 0)
            {
                pnlProduct.Visible = false;
                lblMessage.Text = "পণ্যটি পাওয়া যায়নি।";
                return;
            }
            DataRow r = t.Rows[0];
            litName.Text = r["ProductName"].ToString();
            litPrice.Text = r["SalePrice"].ToString();
            litDescription.Text = r["Description"].ToString();
            litSpecification.Text = r["Specification"].ToString();
            litWarranty.Text = r["Warranty"].ToString();
            lnkOrder.NavigateUrl = "~/Shop/Order.aspx?v=" + variantId;
            lnkOrder.Visible = (int)r["StockQty"] > 0 && !User.IsInRole("Customer");

            DataTable images = ShopRepository.Query("dbo.usp_ProductImage_List", "@ProductID", (int)r["ProductID"]);
            if (images.Rows.Count > 0) mainImage.Src = "~/Uploads/Products/" + images.Rows[0]["ImagePath"];
            rptImages.DataSource = images;
            rptImages.DataBind();
        }
    }
}
