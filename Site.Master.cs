using System;
using System.Web.Security;
using System.Web.UI;

namespace ECommerce
{
    public partial class SiteMaster : MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            phGuest.Visible = !Request.IsAuthenticated;
            btnLogout.Visible = Request.IsAuthenticated;
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            FormsAuthentication.SignOut();
            Response.Redirect("~/Default.aspx");
        }
    }
}
