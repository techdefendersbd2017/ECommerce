using System;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Text.RegularExpressions;
using ECommerce.DataAccess;
using ECommerce.Helpers;

namespace ECommerce.BusinessLogic
{
    public class AuthService
    {
        private readonly UserRepository _users = new UserRepository();

        // Returns UserID, or 0 when login fails
        public int Login(string email, string password)
        {
            DataTable t = _users.GetForLogin((email ?? "").Trim());
            if (t.Rows.Count == 0) return 0;
            DataRow r = t.Rows[0];
            if (!(bool)r["IsActive"] || (bool)r["IsLocked"]) return 0;

            int userId = (int)r["UserID"];
            bool ok = PasswordHelper.Verify(password, (byte[])r["PasswordSalt"], (int)r["PasswordIterations"], (byte[])r["PasswordHash"]);
            _users.UpdateLoginResult(userId, ok);
            return ok ? userId : 0;
        }

        public string[] GetRoles(int userId)
        {
            return _users.GetRoles(userId).AsEnumerable().Select(r => r.Field<string>("RoleName")).ToArray();
        }

        // Returns null on success, otherwise an error message
        public string RegisterCustomer(string name, string email, string mobile, string password)
        {
            return Create("dbo.usp_User_RegisterCustomer", name, email, mobile, password);
        }

        public string CreateSuperAdmin(string name, string email, string mobile, string password)
        {
            return Create("dbo.usp_User_CreateSuperAdmin", name, email, mobile, password);
        }

        public string RegisterSeller(string name, string email, string mobile, string password, string store, string address)
        {
            store = (store ?? "").Trim();
            address = (address ?? "").Trim();
            if (store.Length < 2 || store.Length > 150) return "Store name must be 2-150 characters.";
            if (address.Length < 5 || address.Length > 300) return "Address must be 5-300 characters.";
            return Create("dbo.usp_User_RegisterSeller", name, email, mobile, password,
                SqlHelper.Param("@StoreName", SqlDbType.NVarChar, store, 150),
                SqlHelper.Param("@Address", SqlDbType.NVarChar, address, 300));
        }

        private string Create(string procedure, string name, string email, string mobile, string password, params SqlParameter[] extra)
        {
            name = (name ?? "").Trim();
            email = (email ?? "").Trim();
            mobile = (mobile ?? "").Trim();
            password = password ?? "";

            if (name.Length < 2 || name.Length > 100) return "Name must be 2-100 characters.";
            if (email.Length > 150 || !Regex.IsMatch(email, @"^[^@\s]+@[^@\s]+\.[^@\s]+$")) return "Invalid email.";
            if (!Regex.IsMatch(mobile, @"^01[3-9][0-9]{8}$")) return "Invalid Bangladeshi mobile number.";
            if (password.Length < 8 || password.Length > 100) return "Password must be 8-100 characters.";

            byte[] salt = PasswordHelper.NewSalt();
            try
            {
                _users.Create(procedure, name, email, mobile,
                    PasswordHelper.Hash(password, salt, PasswordHelper.Iterations), salt, PasswordHelper.Iterations, extra);
                return null;
            }
            catch (SqlException ex)
            {
                if (ex.Number == 2601 || ex.Number == 2627) return "Email or mobile is already registered.";
                if (ex.Number == 50002) return "Super Admin already exists.";
                throw;
            }
        }
    }
}
