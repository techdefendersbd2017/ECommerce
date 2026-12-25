using System;
using System.IO;
using System.Web.UI.WebControls;
using ECommerce.BusinessLogic;
using ECommerce.DataAccess;
using ECommerce.Helpers;

namespace ECommerce.Account
{
    public partial class MyOrders : BasePage
    {
        private int UserId { get { return int.Parse(User.Identity.Name); } }
        protected void Page_Load(object sender, EventArgs e) { if (!IsPostBack) Bind(); }
        private void Bind()
        {
            gvOrders.DataSource = ShopRepository.Query("dbo.usp_Order_ListCustomer", "@UserID", UserId);
            gvOrders.DataBind();
        }

    }
}
