using System;
using System.Security.Principal;
using System.Web;
using ECommerce.BusinessLogic;

namespace ECommerce
{
    public class Global : HttpApplication
    {
        // Roles are read from the database, so a disabled user loses access at once
        protected void Application_PostAuthenticateRequest(object sender, EventArgs e)
        {
            int userId;
            if (User == null || !User.Identity.IsAuthenticated || !int.TryParse(User.Identity.Name, out userId)) return;
            Context.User = new GenericPrincipal(User.Identity, new AuthService().GetRoles(userId));
        }
    }
}
