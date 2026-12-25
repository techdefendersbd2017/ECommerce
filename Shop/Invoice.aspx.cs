using System;
using System.Data;
using System.Linq;
using System.Text;
using System.Web;
using System.Web.Security;
using ECommerce.DataAccess;
using ECommerce.Helpers;

namespace ECommerce.Shop
{
    public partial class Invoice : BasePage
    {
        // Signed token lets a guest open only their own invoice
        public static string Token(int orderId)
        {
            return HttpServerUtility.UrlTokenEncode(MachineKey.Protect(Encoding.UTF8.GetBytes(orderId.ToString()), "invoice"));
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            int orderId = 0;
            object seller = null, customer = null;
            string token = Request.QueryString["t"];
            if (!string.IsNullOrEmpty(token))
            {
                try
                {
                    byte[] data = MachineKey.Unprotect(HttpServerUtility.UrlTokenDecode(token), "invoice");
                    int.TryParse(Encoding.UTF8.GetString(data), out orderId);
                }
                catch (Exception) { orderId = 0; } // invalid or changed token
            }
            else if (User.Identity.IsAuthenticated)
            {
                int.TryParse(Request.QueryString["o"], out orderId);
                int userId = int.Parse(User.Identity.Name);
                if (!User.IsInRole("Admin") && !User.IsInRole("SuperAdmin"))
                {
                    if (User.IsInRole("Seller")) seller = userId;
                    else customer = userId;
                }
            }

            DataTable t = orderId > 0
                ? ShopRepository.Query("dbo.usp_Invoice_Get", "@OrderID", orderId, "@SellerUserID", seller, "@CustomerUserID", customer)
                : new DataTable();
            if (t.Rows.Count == 0)
            {
                lblMessage.Text = "Invoice পাওয়া যায়নি।";
                return;
            }
            rptInvoices.DataSource = t.AsEnumerable()
                .GroupBy(r => (string)r["SellerOrderNo"])
                .Select(g => new { Head = g.CopyToDataTable().DefaultView[0], Lines = g.CopyToDataTable().DefaultView })
                .ToList();
            rptInvoices.DataBind();
        }
    }
}
