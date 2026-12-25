using System;
using System.Data;
using System.Data.SqlClient;
using System.Text.RegularExpressions;
using ECommerce.DataAccess;
using ECommerce.Helpers;

namespace ECommerce.Shop
{
    public partial class Order : BasePage
    {
        private int VariantId
        {
            get { int id; int.TryParse(Request.QueryString["v"], out id); return id; }
        }

        private string Items(int qty)
        {
            return "<c><i v=\"" + VariantId + "\" q=\"" + qty + "\"/></c>";
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;
            DataTable t = ShopRepository.Query("dbo.usp_Shop_CartItems", "@Items", Items(1));
            if (t.Rows.Count == 0 || (int)t.Rows[0]["StockQty"] < 1)
            {
                pnlForm.Visible = false;
                lblMessage.Text = "দুঃখিত, পণ্যটি এখন নেই।";
                return;
            }
            litName.Text = (string)t.Rows[0]["ProductName"];
            litPrice.Text = t.Rows[0]["SalePrice"].ToString();
            ddlZone.DataSource = ShopRepository.Query("dbo.usp_Shipping_List");
            ddlZone.DataBind();
        }

        protected void btnOrder_Click(object sender, EventArgs e)
        {
            string name = txtName.Text.Trim(), mobile = txtMobile.Text.Trim(), address = txtAddress.Text.Trim();
            int qty;
            if (!int.TryParse(txtQty.Text, out qty) || qty < 1 || qty > 20) { lblMessage.Text = "সংখ্যা ১ থেকে ২০ দিন।"; return; }
            if (name.Length < 2 || name.Length > 100) { lblMessage.Text = "আপনার নাম লিখুন।"; return; }
            if (!Regex.IsMatch(mobile, "^01[3-9][0-9]{8}$")) { lblMessage.Text = "সঠিক মোবাইল নম্বর দিন।"; return; }
            if (address.Length < 5 || address.Length > 300) { lblMessage.Text = "পুরো ঠিকানা লিখুন।"; return; }

            byte zone = byte.Parse(ddlZone.SelectedValue);
            try
            {
                DataTable order = ShopRepository.Query("dbo.usp_Order_PlaceGuest", "@Items", Items(qty), "@Name", name,
                    "@Mobile", mobile, "@Address", address, "@Area", "-",
                    "@District", zone == 1 ? "ঢাকা" : "ঢাকার বাইরে", "@Zone", zone);
                pnlForm.Visible = false;
                int orderId = int.Parse(order.Rows[0]["OrderNo"].ToString().Substring(3)) - 100000;
                lnkInvoice.NavigateUrl = "~/Shop/Invoice.aspx?t=" + Invoice.Token(orderId);
                lnkInvoice.Visible = true;
                lblMessage.Text = "ধন্যবাদ! অর্ডার হয়েছে। অর্ডার নম্বর " + order.Rows[0]["OrderNo"]
                    + ", মোট ৳" + order.Rows[0]["GrandTotal"] + "।";
            }
            catch (SqlException ex)
            {
                if (ex.Number < 50000) throw;
                lblMessage.Text = ex.Number == 50031 ? "এত সংখ্যক পণ্য stock-এ নেই।" : "অর্ডার করা যায়নি।";
            }
        }
    }
}
