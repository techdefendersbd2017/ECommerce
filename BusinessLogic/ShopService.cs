using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using ECommerce.DataAccess;

namespace ECommerce.BusinessLogic
{
    public static class ShopService
    {
        // Returns null on success, otherwise the business error from the procedure
        public static string Run(string procedure, params object[] pairs)
        {
            try
            {
                ShopRepository.Query(procedure, pairs);
                return null;
            }
            catch (SqlException ex)
            {
                if (ex.Number >= 50000) return ex.Message;
                throw;
            }
        }
    }

    // Cart of a visitor who has not logged in (kept in Session)
    public static class GuestCart
    {
        public static Dictionary<int, int> Items
        {
            get
            {
                var items = HttpContext.Current.Session["GuestCart"] as Dictionary<int, int>;
                if (items == null) HttpContext.Current.Session["GuestCart"] = items = new Dictionary<int, int>();
                return items;
            }
        }

        public static string ToXml()
        {
            return "<c>" + string.Concat(Items.Select(i => "<i v=\"" + i.Key + "\" q=\"" + i.Value + "\"/>")) + "</c>";
        }

        public static void Change(int variantId, int delta)
        {
            int qty;
            Items.TryGetValue(variantId, out qty);
            qty += delta;
            if (qty <= 0) Items.Remove(variantId);
            else if (qty <= 20 && (Items.ContainsKey(variantId) || Items.Count < 30)) Items[variantId] = qty;
        }
    }
}
