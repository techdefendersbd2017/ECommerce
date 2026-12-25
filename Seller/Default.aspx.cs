using System;
using System.Web.UI.WebControls;
using ECommerce.BusinessLogic;
using ECommerce.DataAccess;
using ECommerce.Helpers;

namespace ECommerce.Seller
{
    public partial class Default : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            var table = new SellerRepository().Get(int.Parse(User.Identity.Name));
            if (table.Rows.Count == 0) return;
            litStore.Text = (string)table.Rows[0]["StoreName"];
            byte status = (byte)table.Rows[0]["ApprovalStatus"];
            lblStatus.Text = status == 1 ? "আপনার দোকান অনুমোদিত।" : status == 2 ? "আবেদনটি বাতিল হয়েছে।" : "আবেদনটি অনুমোদনের অপেক্ষায় আছে।";
        }
    }
}
