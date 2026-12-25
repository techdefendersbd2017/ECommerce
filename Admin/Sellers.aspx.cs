using System;
using System.Web.UI.WebControls;
using ECommerce.BusinessLogic;
using ECommerce.DataAccess;
using ECommerce.Helpers;

namespace ECommerce.Admin
{
    public partial class Sellers : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) Bind();
        }

        protected void gvSellers_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "Approve" && e.CommandName != "Reject") return;
            int row = Convert.ToInt32(e.CommandArgument);
            new SellerRepository().Approve((int)gvSellers.DataKeys[row].Value,
                (byte)(e.CommandName == "Approve" ? 1 : 2), int.Parse(User.Identity.Name));
            Bind();
        }

        private void Bind()
        {
            gvSellers.DataSource = new SellerRepository().List();
            gvSellers.DataBind();
        }
    }
}
