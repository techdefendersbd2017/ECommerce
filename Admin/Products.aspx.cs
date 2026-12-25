using System;
using System.IO;
using System.Web.UI.WebControls;
using ECommerce.BusinessLogic;
using ECommerce.DataAccess;
using ECommerce.Helpers;

namespace ECommerce.Admin
{
    public partial class Products : BasePage
    {
        private int UserId { get { return int.Parse(User.Identity.Name); } }
        protected void Page_Load(object sender, EventArgs e) { if (!IsPostBack) Bind(); }
        private void Bind()
        {
            gvProducts.DataSource = ShopRepository.Query("dbo.usp_Product_ListPending");
            gvProducts.DataBind();
        }
        protected void Grid_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            var grid = gvProducts;
            int row;
            if (!int.TryParse(e.CommandArgument as string, out row)) return;
            int id = (int)grid.DataKeys[row].Value;
            ShopService.Run("dbo.usp_Product_Approve", "@ProductID", id,
                "@Status", (byte)(e.CommandName == "Approve" ? 1 : 2), "@AdminID", UserId);
            Bind();
        }

    }
}
