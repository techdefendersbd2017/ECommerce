using System;
using System.Configuration;
using System.Web;
using System.Web.Security;
using ECommerce.BusinessLogic;
using ECommerce.Helpers;

namespace ECommerce.Account
{
    public partial class Register : BasePage
    {
        protected void btnSubmit_Click(object sender, EventArgs e)
        {
            if (!IsValid) return;
            string error = new AuthService().RegisterCustomer(txtName.Text, txtEmail.Text, txtMobile.Text, txtPassword.Text);
            if (error == null) Response.Redirect("~/Account/Login.aspx");
            lblMessage.Text = error;
        }
    }
}
