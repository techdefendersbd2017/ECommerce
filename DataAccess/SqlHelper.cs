using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace ECommerce.DataAccess
{
    public static class SqlHelper
    {
        private static string ConnectionString
        {
            get { return ConfigurationManager.ConnectionStrings["ECommerceDB"].ConnectionString; }
        }

        public static SqlParameter Param(string name, SqlDbType type, object value, int size = 0)
        {
            var p = new SqlParameter(name, type) { Value = value ?? System.DBNull.Value };
            if (size != 0) p.Size = size;
            return p;
        }

        public static DataTable Query(string procedure, params SqlParameter[] parameters)
        {
            using (var con = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(procedure, con) { CommandType = CommandType.StoredProcedure })
            using (var adapter = new SqlDataAdapter(cmd))
            {
                cmd.Parameters.AddRange(parameters);
                var table = new DataTable();
                adapter.Fill(table);
                return table;
            }
        }
    }
}
