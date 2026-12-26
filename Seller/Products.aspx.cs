using System;
using System.IO;
using System.Web.UI.WebControls;
using ECommerce.BusinessLogic;
using ECommerce.DataAccess;
using ECommerce.Helpers;

namespace ECommerce.Seller
{
    public partial class Products : BasePage
    {
        private int UserId { get { return int.Parse(User.Identity.Name); } }
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;
            ddlCategory.DataSource = ShopRepository.Query("dbo.usp_Category_List");
            ddlCategory.DataBind();
            Bind();
        }
        private void Bind()
        {
            gvProducts.DataSource = ShopRepository.Query("dbo.usp_Product_ListSeller", "@UserID", UserId);
            gvProducts.DataBind();
        }
        protected void btnSave_Click(object sender, EventArgs e)
        {
            decimal price; int qty;
            string name = txtName.Text.Trim();
            if (name.Length < 2 || name.Length > 200 || !decimal.TryParse(txtPrice.Text, out price) || price <= 0
                || !int.TryParse(txtQty.Text, out qty) || qty < 0)
            {
                lblMessage.Text = "নাম, দাম ও stock সঠিকভাবে দিন।";
                return;
            }
            if (txtDescription.Text.Length > 4000 || txtSpecification.Text.Length > 4000 || txtWarranty.Text.Length > 500)
            {
                lblMessage.Text = "লেখা বেশি বড় হয়েছে।";
                return;
            }
            string ext = Path.GetExtension(fuImage.FileName).ToLowerInvariant();
            byte[] data = fuImage.FileBytes;
            bool jpg = (ext == ".jpg" || ext == ".jpeg") && data.Length > 3 && data[0] == 0xFF && data[1] == 0xD8;
            bool png = ext == ".png" && data.Length > 3 && data[0] == 0x89 && data[1] == 0x50;
            if (!(jpg || png) || data.Length > 2 * 1024 * 1024)
            {
                lblMessage.Text = "২ MB-এর মধ্যে JPG বা PNG ছবি দিন।";
                return;
            }
            string file = Guid.NewGuid().ToString("N") + ext;
            string path = Server.MapPath("~/Uploads/Products/" + file);
            Directory.CreateDirectory(Path.GetDirectoryName(path));
            File.WriteAllBytes(path, data);
            string error = ShopService.Run("dbo.usp_Product_Save", "@UserID", UserId, "@Name", name,
                "@CategoryID", int.Parse(ddlCategory.SelectedValue), "@Price", price, "@Qty", qty,
                "@Description", txtDescription.Text.Trim(), "@Image", file,
                "@Specification", txtSpecification.Text.Trim(), "@Warranty", txtWarranty.Text.Trim());
            if (error != null) File.Delete(path);
            lblMessage.Text = error ?? "জমা হয়েছে। Admin অনুমোদন করলে দেখা যাবে।";
            Bind();
        }
    }
}
