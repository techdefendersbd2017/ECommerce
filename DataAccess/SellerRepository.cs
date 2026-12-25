using System.Data;

namespace ECommerce.DataAccess
{
    public class SellerRepository
    {
        public DataTable Get(int userId)
        {
            return SqlHelper.Query("dbo.usp_Seller_Get", SqlHelper.Param("@UserID", SqlDbType.Int, userId));
        }

        public DataTable List()
        {
            return SqlHelper.Query("dbo.usp_Seller_List");
        }

        public void Approve(int sellerId, byte status, int adminId)
        {
            SqlHelper.Query("dbo.usp_Seller_Approve",
                SqlHelper.Param("@SellerID", SqlDbType.Int, sellerId),
                SqlHelper.Param("@Status", SqlDbType.TinyInt, status),
                SqlHelper.Param("@AdminID", SqlDbType.Int, adminId));
        }
    }
}
