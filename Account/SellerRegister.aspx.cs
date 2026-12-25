using System;
using System.Web.UI.WebControls;
using ECommerce.BusinessLogic;
using ECommerce.DataAccess;
using ECommerce.Helpers;

namespace ECommerce.Account
{
    public partial class SellerRegister : BasePage
    {
        protected void btnSubmit_Click(object sender, EventArgs e)
        {
            string error = new AuthService().RegisterSeller(txtName.Text, txtEmail.Text, txtMobile.Text,
                txtPassword.Text, txtStore.Text, txtAddress.Text);
            if (error == null) Response.Redirect("~/Account/Login.aspx?ReturnUrl=" + ResolveUrl("~/Seller/Default.aspx"));
            lblMessage.Text = error;
        }
    }
}
