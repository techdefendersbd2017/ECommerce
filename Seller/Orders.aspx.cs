using System;
using System.IO;
using System.Web.UI.WebControls;
using ECommerce.BusinessLogic;
using ECommerce.DataAccess;
using ECommerce.Helpers;

namespace ECommerce.Seller
{
    public partial class Orders : BasePage
    {
        private int UserId { get { return int.Parse(User.Identity.Name); } }
        protected void Page_Load(object sender, EventArgs e) { if (!IsPostBack) Bind(); }
        private void Bind()
        {
            gvOrders.DataSource = ShopRepository.Query("dbo.usp_SellerOrder_List", "@UserID", UserId);
            gvOrders.DataBind();
        }
        protected void Grid_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            var grid = gvOrders;
            int row;
            if (!int.TryParse(e.CommandArgument as string, out row)) return;
            int id = (int)grid.DataKeys[row].Value;
            lblMessage.Text = ShopService.Run("dbo.usp_SellerOrder_ChangeStatus", "@UserID", UserId,
                "@SellerOrderID", id, "@Cancel", e.CommandName == "CancelOrder");
            Bind();
        }

    }
}
