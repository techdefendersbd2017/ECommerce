using System.Security.Cryptography;

namespace ECommerce.Helpers
{
    public static class PasswordHelper
    {
        public const int Iterations = 600000;

        public static byte[] NewSalt()
        {
            var salt = new byte[32];
            using (var rng = RandomNumberGenerator.Create()) rng.GetBytes(salt);
            return salt;
        }

        public static byte[] Hash(string password, byte[] salt, int iterations)
        {
            using (var kdf = new Rfc2898DeriveBytes(password, salt, iterations, HashAlgorithmName.SHA256))
                return kdf.GetBytes(32);
        }

        public static bool Verify(string password, byte[] salt, int iterations, byte[] expected)
        {
            byte[] actual = Hash(password, salt, iterations);
            int diff = actual.Length ^ expected.Length;
            for (int i = 0; i < actual.Length && i < expected.Length; i++) diff |= actual[i] ^ expected[i];
            return diff == 0;
        }
    }
}
