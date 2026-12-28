using System.Diagnostics;
using System.Text;
using System.Text.Json.Nodes;

namespace OsmoDive.Core;

/// <summary>
/// First-run checks for Claude Code on Windows: what a failure was called in the anonymous setup step, and the quick
/// sign-in check. Pure where it can be, so the tests run on any system.
/// </summary>
public static class ClaudeSetup
{
    /// <summary>
    /// A short, fixed name for why the Claude check failed, for the setup step. Only a message that names a login problem
    /// counts as "signed_out"; a timeout, a missing Git Bash or a crash used to be counted as signed out too.
    /// </summary>
    public static string FailureKind(string message)
    {
        var m = message ?? "";
        bool Has(string s) => m.Contains(s, StringComparison.OrdinalIgnoreCase);
        if (Has("git bash") || Has("git-bash") || Has("bash.exe")) return "git_bash";
        if (Has("is not installed") || Has("Only the npm claude.cmd")) return "not_installed";
        if (Has("took too long")) return "timeout";
        if (Has("could not start")) return "start_failed";
        if (Has("broke off")) return "broke_off";
        // Tail.Format words a process that ended with no error text at all as "Claude stopped (exit code N). ... signed in": not proof of a login problem.
        if (Has("Claude stopped") && !Has("): ") && !Has("stopped: ")) return "stopped";
        if (Has("login") || Has("log in") || Has("sign in") || Has("signed in") || Has("auth") || Has("api key") || Has("401") || Has("unauthorized")) return "signed_out";
        return "other";
    }

    /// <summary>The owner is told to sign in only when that is a possible reason.</summary>
    public static bool SuggestsSignIn(string kind) => kind is "signed_out" or "stopped";

    /// <summary>
    /// What <c>claude auth status</c> printed: true when it says loggedIn true, false when it says loggedIn false, null when
    /// it said neither (an older Claude Code, or no JSON). Null never counts as signed out.
    /// </summary>
    public static bool? LoggedIn(string output)
    {
        var start = output.IndexOf('{');
        var end = output.LastIndexOf('}');
        if (start < 0 || end <= start) return null;
        try
        {
            if (JsonNode.Parse(output[start..(end + 1)]) is JsonObject o && o["loggedIn"] is JsonValue v && v.TryGetValue<bool>(out var b)) return b;
        }
        catch (System.Text.Json.JsonException) { }
        return null;
    }

    /// <summary>Runs <c>claude auth status</c> (no model turn, nothing billed) with the same environment as a session. Null when unknown.</summary>
    public static async Task<bool?> AuthStatus(string path, int timeoutMs = 10_000)
    {
        var info = new ProcessStartInfo(path)
        {
            UseShellExecute = false, CreateNoWindow = true,
            RedirectStandardInput = true, RedirectStandardOutput = true, RedirectStandardError = true,
            StandardOutputEncoding = new UTF8Encoding(false), StandardErrorEncoding = new UTF8Encoding(false),
        };
        info.ArgumentList.Add("auth"); info.ArgumentList.Add("status");
        foreach (var key in info.Environment.Keys.ToList())
            if (ClaudeSession.Drops(key)) info.Environment.Remove(key);
        try
        {
            using var p = Process.Start(info);
            if (p is null) return null;
            p.StandardInput.Close();
            using var cts = new CancellationTokenSource(timeoutMs);
            var text = p.StandardOutput.ReadToEndAsync(cts.Token);
            var err = p.StandardError.ReadToEndAsync(cts.Token);
            try { await p.WaitForExitAsync(cts.Token); }
            catch (OperationCanceledException) { try { p.Kill(true); } catch (Exception) { } return null; }
            return LoggedIn(await text + await err);
        }
        catch (Exception) { return null; }
    }

    /// <summary>The visible PowerShell command that signs in. The owner sees it run.</summary>
    public static string SignInCommand(string exe) => "& '" + exe.Replace("'", "''") + "' auth login";

    /// <summary>The visible PowerShell command that installs Claude Code for Windows, then signs in.</summary>
    public const string InstallCommand = "irm https://claude.ai/install.ps1 | iex; & \"$env:USERPROFILE\\.local\\bin\\claude.exe\" auth login";
}
