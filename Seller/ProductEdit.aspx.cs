using System;
using System.Data;
using System.IO;
using System.Web.UI.WebControls;
using ECommerce.BusinessLogic;
using ECommerce.DataAccess;
using ECommerce.Helpers;

namespace ECommerce.Seller
{
    public partial class ProductEdit : BasePage
    {
        private int UserId { get { return int.Parse(User.Identity.Name); } }

        private int ProductId
        {
            get { int id; int.TryParse(Request.QueryString["id"], out id); return id; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;
            DataTable t = ShopRepository.Query("dbo.usp_Product_GetForSeller", "@UserID", UserId, "@ProductID", ProductId);
            if (t.Rows.Count == 0)
            {
                pnlForm.Visible = false;
                lblMessage.Text = "পণ্যটি পাওয়া যায়নি।";
                return;
            }
            litName.Text = t.Rows[0]["ProductName"].ToString();
            txtDescription.Text = t.Rows[0]["Description"].ToString();
            txtSpecification.Text = t.Rows[0]["Specification"].ToString();
            txtWarranty.Text = t.Rows[0]["Warranty"].ToString();
            BindImages();
        }

        private void BindImages()
        {
            rptImages.DataSource = ShopRepository.Query("dbo.usp_ProductImage_List", "@ProductID", ProductId);
            rptImages.DataBind();
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (txtDescription.Text.Length > 4000 || txtSpecification.Text.Length > 4000 || txtWarranty.Text.Length > 500)
            {
                lblMessage.Text = "লেখা বেশি বড় হয়েছে।";
                return;
            }
            lblMessage.Text = ShopService.Run("dbo.usp_Product_SaveDetails", "@UserID", UserId, "@ProductID", ProductId,
                "@Description", txtDescription.Text.Trim(), "@Specification", txtSpecification.Text.Trim(),
                "@Warranty", txtWarranty.Text.Trim()) ?? "Save হয়েছে।";
        }

        protected void btnUpload_Click(object sender, EventArgs e)
        {
            int saved = 0, skipped = 0;
            foreach (var posted in fuImages.PostedFiles)
            {
                string ext = Path.GetExtension(posted.FileName).ToLowerInvariant();
                var data = new byte[posted.ContentLength];
                using (var reader = new BinaryReader(posted.InputStream)) data = reader.ReadBytes(data.Length);
                bool jpg = (ext == ".jpg" || ext == ".jpeg") && data.Length > 3 && data[0] == 0xFF && data[1] == 0xD8;
                bool png = ext == ".png" && data.Length > 3 && data[0] == 0x89 && data[1] == 0x50;
                if (!(jpg || png) || data.Length > 2 * 1024 * 1024) { skipped++; continue; }

                string file = Guid.NewGuid().ToString("N") + ext;
                string path = Server.MapPath("~/Uploads/Products/" + file);
                Directory.CreateDirectory(Path.GetDirectoryName(path));
                File.WriteAllBytes(path, data);
                if (ShopService.Run("dbo.usp_ProductImage_Add", "@UserID", UserId, "@ProductID", ProductId, "@Image", file) == null) saved++;
                else { File.Delete(path); skipped++; }
            }
            lblMessage.Text = saved + "টি ছবি যোগ হয়েছে, " + skipped + "টি বাদ পড়েছে।";
            BindImages();
        }

        protected void rptImages_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            ShopService.Run("dbo.usp_ProductImage_Delete", "@UserID", UserId, "@ImageID", Convert.ToInt32(e.CommandArgument));
            BindImages();
        }
    }
}
