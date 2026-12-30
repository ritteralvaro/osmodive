namespace OsmoDive.Core;

/// <summary>The rules for "Start at login" on Windows. The registry work is in the app.</summary>
public static class StartAtLogin
{
    public static string Command(string exe) => $"\"{exe}\"";

    /// <summary>Task Manager and Windows Settings record "off" here: an odd first byte.</summary>
    public static bool Disabled(byte[]? approved) => approved is { Length: > 0 } && (approved[0] & 1) != 0;

    /// <summary>A copy run from inside a zip (the temp folder) or a developer build must not add itself.</summary>
    public static bool Registrable(string? exe, string temp) =>
        exe is not null
        && exe.EndsWith("OsmoDive.exe", StringComparison.OrdinalIgnoreCase)
        && !(temp.Length > 0 && exe.StartsWith(temp, StringComparison.OrdinalIgnoreCase))
        && !exe.Contains("\\bin\\Debug\\", StringComparison.OrdinalIgnoreCase)
        && !exe.Contains("\\bin\\Release\\", StringComparison.OrdinalIgnoreCase);
}
