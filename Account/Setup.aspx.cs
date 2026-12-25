using System;
using System.Configuration;
using System.Web;
using System.Web.Security;
using ECommerce.BusinessLogic;
using ECommerce.Helpers;

namespace ECommerce.Account
{
    public partial class Setup : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Works only on the server itself and only while SetupKey is set
            if (!Request.IsLocal || string.IsNullOrEmpty(ConfigurationManager.AppSettings["SetupKey"]))
                throw new HttpException(404, "Not found");
        }

        protected void btnSubmit_Click(object sender, EventArgs e)
        {
            if (!IsValid) return;
            if (txtKey.Text != ConfigurationManager.AppSettings["SetupKey"]) { lblMessage.Text = "Wrong setup key."; return; }
            string error = new AuthService().CreateSuperAdmin(txtName.Text, txtEmail.Text, txtMobile.Text, txtPassword.Text);
            if (error == null) Response.Redirect("~/Account/Login.aspx");
            lblMessage.Text = error;
        }
    }
}
