using System;
using System.IO;
using System.Web.UI.WebControls;
using ECommerce.BusinessLogic;
using ECommerce.DataAccess;
using ECommerce.Helpers;

namespace ECommerce.Shop
{
    public partial class Cart : BasePage
    {
        private int UserId { get { return int.Parse(User.Identity.Name); } }
        protected void Page_Load(object sender, EventArgs e) { if (!IsPostBack) Bind(); }
        private bool IsCustomer { get { return User.IsInRole("Customer"); } }

        private void Bind()
        {
            gvCart.DataSource = IsCustomer
                ? ShopRepository.Query("dbo.usp_Cart_Get", "@UserID", UserId)
                : ShopRepository.Query("dbo.usp_Shop_CartItems", "@Items", GuestCart.ToXml());
            gvCart.DataBind();
        }
        protected void Grid_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            var grid = gvCart;
            int row;
            if (!int.TryParse(e.CommandArgument as string, out row)) return;
            int id = (int)grid.DataKeys[row].Value;
            int delta = e.CommandName == "Plus" ? 1 : -1;
            if (IsCustomer)
                lblMessage.Text = ShopService.Run("dbo.usp_Cart_Change", "@UserID", UserId, "@VariantID", id, "@Delta", delta);
            else
                GuestCart.Change(id, delta);
            Bind();
        }
        protected void btnOrder_Click(object sender, EventArgs e)
        {
            string name = txtName.Text.Trim(), mobile = txtMobile.Text.Trim(), address = txtAddress.Text.Trim(),
                area = txtArea.Text.Trim(), district = txtDistrict.Text.Trim();
            if (name == "" || address == "" || area == "" || district == "" || name.Length > 100 || address.Length > 300
                || area.Length > 100 || district.Length > 60 || !System.Text.RegularExpressions.Regex.IsMatch(mobile, "^01[3-9][0-9]{8}$"))
            {
                lblMessage.Text = "ঠিকানার সব ঘর সঠিকভাবে পূরণ করুন।";
                return;
            }
            byte zone = byte.Parse(ddlZone.SelectedValue);
            if (IsCustomer)
            {
                string error = ShopService.Run("dbo.usp_Order_Place", "@UserID", UserId, "@Name", name, "@Mobile", mobile,
                    "@Address", address, "@Area", area, "@District", district, "@Zone", zone);
                if (error == null) Response.Redirect("~/Account/MyOrders.aspx");
                lblMessage.Text = error;
                return;
            }
            try
            {
                var order = ShopRepository.Query("dbo.usp_Order_PlaceGuest", "@Items", GuestCart.ToXml(), "@Name", name,
                    "@Mobile", mobile, "@Address", address, "@Area", area, "@District", district, "@Zone", zone);
                GuestCart.Items.Clear();
                btnOrder.Enabled = false;
                lblMessage.Text = "ধন্যবাদ! আপনার order নম্বর " + order.Rows[0]["OrderNo"] + ", মোট ৳" + order.Rows[0]["GrandTotal"]
                    + "। নম্বরটি লিখে রাখুন।";
                Bind();
            }
            catch (System.Data.SqlClient.SqlException ex)
            {
                if (ex.Number < 50000) throw;
                lblMessage.Text = ex.Message;
            }
        }
    }
}
