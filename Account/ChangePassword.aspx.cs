using System;
using ECommerce.DataAccess;
using ECommerce.Helpers;

namespace ECommerce.Account
{
    public partial class ChangePassword : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!User.Identity.IsAuthenticated) Response.Redirect("~/Account/Login.aspx");
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            int userId = int.Parse(User.Identity.Name);
            var t = ShopRepository.Query("dbo.usp_User_GetPassword", "@UserID", userId);
            if (t.Rows.Count == 0 || !PasswordHelper.Verify(txtOld.Text, (byte[])t.Rows[0]["PasswordSalt"],
                    (int)t.Rows[0]["PasswordIterations"], (byte[])t.Rows[0]["PasswordHash"]))
            {
                lblMessage.Text = "বর্তমান password সঠিক নয়।";
                return;
            }
            if (txtNew.Text.Length < 8 || txtNew.Text.Length > 100)
            {
                lblMessage.Text = "নতুন password ৮ থেকে ১০০ অক্ষর হতে হবে।";
                return;
            }
            byte[] salt = PasswordHelper.NewSalt();
            ShopRepository.Query("dbo.usp_User_ChangePassword", "@UserID", userId,
                "@Hash", PasswordHelper.Hash(txtNew.Text, salt, PasswordHelper.Iterations),
                "@Salt", salt, "@Iterations", PasswordHelper.Iterations);
            lblMessage.Text = "Password পরিবর্তন হয়েছে।";
        }
    }
}
