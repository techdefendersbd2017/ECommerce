using System;
using System.Configuration;
using System.Web;
using System.Web.Security;
using ECommerce.BusinessLogic;
using ECommerce.Helpers;

namespace ECommerce.Account
{
    public partial class Login : BasePage
    {
        protected void btnSubmit_Click(object sender, EventArgs e)
        {
            if (!IsValid) return;
            int userId = new AuthService().Login(txtEmail.Text, txtPassword.Text);
            if (userId == 0)
            {
                lblMessage.Text = "Login failed. Check your details or try again after 15 minutes.";
                return;
            }
            FormsAuthentication.SetAuthCookie(userId.ToString(), false);

            // Only local return URLs (prevents open redirect)
            string url = Request.QueryString["ReturnUrl"];
            bool local = !string.IsNullOrEmpty(url) && url.StartsWith("/") && !url.StartsWith("//") && !url.StartsWith("/\\");
            Response.Redirect(local ? url : "~/Default.aspx");
        }
    }
}
