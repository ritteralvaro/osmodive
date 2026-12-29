using System.IO;
using System.Security.Cryptography;
using System.Text;
using OsmoDive.Core;

namespace OsmoDive.App;

/// <summary>API keys, one file per server, encrypted for this Windows account (DPAPI). Never in settings.json or the logs.</summary>
internal sealed class Secrets : ISecretStore
{
    public static readonly Secrets Store = new();

    private static string PathFor(string server) =>
        Path.Combine(Settings.Folder, "keys", Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(server))) + ".key");

    public string? Get(string server)
    {
        try
        {
            var path = PathFor(server);
            return File.Exists(path) ? Encoding.UTF8.GetString(ProtectedData.Unprotect(File.ReadAllBytes(path), null, DataProtectionScope.CurrentUser)) : null;
        }
        catch (Exception e) { Native.Log("read key", e); return null; }
    }

    /// <summary>Throws when the key cannot be saved, so the window can say so.</summary>
    public void Set(string server, string secret)
    {
        var path = PathFor(server);
        Directory.CreateDirectory(Path.GetDirectoryName(path)!);
        File.WriteAllBytes(path + ".tmp", ProtectedData.Protect(Encoding.UTF8.GetBytes(secret), null, DataProtectionScope.CurrentUser));
        File.Move(path + ".tmp", path, overwrite: true);
    }

    public void Delete(string server)
    {
        try { File.Delete(PathFor(server)); }
        catch (Exception e) { Native.Log("delete key", e); }
    }
}
