using System;
using System.Data;
using System.IO;
using System.Web.UI.WebControls;
using ECommerce.BusinessLogic;
using ECommerce.DataAccess;
using ECommerce.Helpers;

namespace ECommerce.Admin
{
    public partial class Banners : BasePage
    {
        private const int MaxBytes = 2 * 1024 * 1024;
        private int UserId { get { return int.Parse(User.Identity.Name); } }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) Bind();
        }

        protected void btnUpload_Click(object sender, EventArgs e)
        {
            string title = txtTitle.Text.Trim(), link = txtLink.Text.Trim();
            int sort;
            int.TryParse(txtSort.Text, out sort);

            if (title.Length == 0 || title.Length > 150) { lblMessage.Text = "শিরোনাম দিন (১৫০ অক্ষরের মধ্যে)।"; return; }
            if (link.Length > 300 || !IsSafeLink(link)) { lblMessage.Text = "লিংক ~/ অথবা https:// দিয়ে শুরু হতে হবে।"; return; }
            if (!fuBanner.HasFile || fuBanner.PostedFile.ContentLength > MaxBytes) { lblMessage.Text = "2 MB-এর মধ্যে একটি ছবি দিন।"; return; }

            string ext = Path.GetExtension(fuBanner.FileName).ToLowerInvariant();
            byte[] data = fuBanner.FileBytes;
            bool jpg = (ext == ".jpg" || ext == ".jpeg") && data.Length > 3 && data[0] == 0xFF && data[1] == 0xD8;
            bool png = ext == ".png" && data.Length > 3 && data[0] == 0x89 && data[1] == 0x50;
            if (!(jpg || png)) { lblMessage.Text = "শুধু JPG বা PNG ছবি দেওয়া যাবে।"; return; }

            string file = Guid.NewGuid().ToString("N") + ext;
            string path = Server.MapPath("~/Uploads/Banners/" + file);
            Directory.CreateDirectory(Path.GetDirectoryName(path));
            File.WriteAllBytes(path, data);

            string error;
            try
            {
                error = ShopService.Run("dbo.usp_Banner_Add", "@AdminID", UserId, "@Title", title,
                    "@Image", file, "@LinkUrl", link, "@SortOrder", sort);
            }
            catch
            {
                File.Delete(path);
                throw;
            }
            if (error != null) { File.Delete(path); lblMessage.Text = error; return; }

            lblMessage.Text = "ব্যানার যোগ হয়েছে।";
            txtTitle.Text = txtLink.Text = "";
            txtSort.Text = "0";
            Bind();
        }

        protected void rptBanners_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            int id = Convert.ToInt32(e.CommandArgument);
            if (e.CommandName == "Toggle")
                ShopService.Run("dbo.usp_Banner_Toggle", "@AdminID", UserId, "@BannerID", id);
            else if (e.CommandName == "Delete")
            {
                DataTable t = ShopRepository.Query("dbo.usp_Banner_Delete", "@AdminID", UserId, "@BannerID", id);
                if (t.Rows.Count > 0)
                    File.Delete(Server.MapPath("~/Uploads/Banners/" + Path.GetFileName((string)t.Rows[0]["ImagePath"])));
            }
            Bind();
        }

        private static bool IsSafeLink(string link)
        {
            return link.Length == 0 || link.StartsWith("~/") || link.StartsWith("https://", StringComparison.OrdinalIgnoreCase);
        }

        private void Bind()
        {
            rptBanners.DataSource = ShopRepository.Query("dbo.usp_Banner_List", "@ActiveOnly", false);
            rptBanners.DataBind();
        }
    }
}
