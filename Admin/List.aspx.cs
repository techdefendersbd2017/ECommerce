using System;
using ECommerce.DataAccess;
using ECommerce.Helpers;

namespace ECommerce.Admin
{
    public partial class List : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            gvList.DataSource = ShopRepository.Query("dbo.usp_Admin_List", "@Type", Request.QueryString["type"] ?? "orders");
            gvList.DataBind();
        }
    }
}
