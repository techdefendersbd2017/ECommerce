using System.Data;
using System.Data.SqlClient;

namespace ECommerce.DataAccess
{
    public class UserRepository
    {
        public DataTable GetForLogin(string email)
        {
            return SqlHelper.Query("dbo.usp_User_GetForLogin", SqlHelper.Param("@Email", SqlDbType.NVarChar, email, 150));
        }

        public void UpdateLoginResult(int userId, bool success)
        {
            SqlHelper.Query("dbo.usp_User_UpdateLoginResult",
                SqlHelper.Param("@UserID", SqlDbType.Int, userId),
                SqlHelper.Param("@Success", SqlDbType.Bit, success));
        }

        public DataTable GetRoles(int userId)
        {
            return SqlHelper.Query("dbo.usp_Role_GetByUser", SqlHelper.Param("@UserID", SqlDbType.Int, userId));
        }

        public void Create(string procedure, string name, string email, string mobile, byte[] hash, byte[] salt, int iterations, params SqlParameter[] extra)
        {
            var list = new System.Collections.Generic.List<SqlParameter>(extra)
            {
                SqlHelper.Param("@FullName", SqlDbType.NVarChar, name, 100),
                SqlHelper.Param("@Email", SqlDbType.NVarChar, email, 150),
                SqlHelper.Param("@Mobile", SqlDbType.VarChar, mobile, 20),
                SqlHelper.Param("@Hash", SqlDbType.VarBinary, hash, 64),
                SqlHelper.Param("@Salt", SqlDbType.VarBinary, salt, 32),
                SqlHelper.Param("@Iterations", SqlDbType.Int, iterations)
            };
            SqlHelper.Query(procedure, list.ToArray());
        }
    }
}
