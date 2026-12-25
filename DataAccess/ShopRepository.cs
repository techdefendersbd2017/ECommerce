using System;
using System.Data;
using System.Data.SqlClient;

namespace ECommerce.DataAccess
{
    public static class ShopRepository
    {
        // Arguments are name, value pairs
        public static DataTable Query(string procedure, params object[] pairs)
        {
            var list = new SqlParameter[pairs.Length / 2];
            for (int i = 0; i < list.Length; i++)
                list[i] = new SqlParameter((string)pairs[i * 2], pairs[i * 2 + 1] ?? DBNull.Value);
            return SqlHelper.Query(procedure, list);
        }
    }
}
