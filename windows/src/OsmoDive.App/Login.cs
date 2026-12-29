using System.IO;
using Microsoft.Win32;
using OsmoDive.Core;

namespace OsmoDive.App;

/// <summary>The "Start at login" entry for this Windows account.</summary>
internal static class Login
{
    private const string Run = @"Software\Microsoft\Windows\CurrentVersion\Run";
    private const string Approved = @"Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run";
    private const string Name = "OsmoDive";

    public static bool Available => StartAtLogin.Registrable(Environment.ProcessPath, Path.GetTempPath());

    public static bool TurnedOffInWindows
    {
        get
        {
            try
            {
                using var key = Registry.CurrentUser.OpenSubKey(Approved);
                return StartAtLogin.Disabled(key?.GetValue(Name) as byte[]);
            }
            catch (Exception e) { Native.Log("start at login", e); return false; }
        }
    }

    /// <summary>Writes or removes the entry. Run at each start, so a moved or updated copy keeps the right path.</summary>
    public static void Apply(bool on)
    {
        if (!Available) return;
        try
        {
            using var key = Registry.CurrentUser.CreateSubKey(Run);
            if (on) key.SetValue(Name, StartAtLogin.Command(Environment.ProcessPath!));
            else key.DeleteValue(Name, false);
        }
        catch (Exception e) { Native.Log("start at login", e); }
    }

    /// <summary>The owner ticked the box here, so an earlier "off" from Task Manager goes.</summary>
    public static void Allow()
    {
        try
        {
            using var key = Registry.CurrentUser.OpenSubKey(Approved, true);
            key?.DeleteValue(Name, false);
        }
        catch (Exception e) { Native.Log("start at login", e); }
    }
}
