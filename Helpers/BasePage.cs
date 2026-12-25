using System;
using System.Web.UI;

namespace ECommerce.Helpers
{
    public class BasePage : Page
    {
        protected override void OnInit(EventArgs e)
        {
            // CSRF protection for logged-in postbacks
            if (User.Identity.IsAuthenticated) ViewStateUserKey = User.Identity.Name;
            base.OnInit(e);
        }
    }
}
