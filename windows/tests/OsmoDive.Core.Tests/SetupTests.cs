using OsmoDive.Core;
using Xunit;

namespace OsmoDive.Core.Tests;

public class SetupTests
{
    [Theory]
    [InlineData("Claude took too long, so I stopped. Try again.", "timeout")]
    [InlineData("Claude Code could not start: The system cannot find the file", "start_failed")]
    [InlineData("Claude Code is not installed. Install it and sign in, or choose another AI model in the OsmoDive window.", "not_installed")]
    [InlineData(ClaudeSession.ShimOnlyText, "not_installed")]
    [InlineData("Claude stopped (exit code 1): Claude Code on Windows requires git-bash", "git_bash")]
    [InlineData("Claude stopped (exit code 1). Open Claude Code and check you are signed in.", "stopped")]
    [InlineData("Claude stopped (exit code 1): Not logged in. Please run /login Check you are signed in.", "signed_out")]
    [InlineData("Claude: Invalid API key. Please run /login", "signed_out")]
    [InlineData("Claude's reply broke off, so I stopped. Try again.", "broke_off")]
    [InlineData("Claude: overloaded", "other")]
    public void FailureKindNamesTheReason(string message, string kind) => Assert.Equal(kind, ClaudeSetup.FailureKind(message));

    [Fact]
    public void OnlyLoginProblemsSuggestSigningIn()
    {
        Assert.True(ClaudeSetup.SuggestsSignIn("signed_out"));
        Assert.True(ClaudeSetup.SuggestsSignIn("stopped"));
        Assert.False(ClaudeSetup.SuggestsSignIn("timeout"));
        Assert.False(ClaudeSetup.SuggestsSignIn("git_bash"));
    }

    [Theory]
    [InlineData("{\"loggedIn\": true, \"authMethod\": \"claude.ai\"}", true)]
    [InlineData("{\"loggedIn\":false}", false)]
    [InlineData("{\n  \"loggedIn\" : false,\n  \"x\": 1\n}\n", false)]
    [InlineData("warning: update available\n{\"loggedIn\": true}", true)]
    [InlineData("unknown command auth", null)]
    [InlineData("", null)]
    [InlineData("{\"other\": 1}", null)]
    [InlineData("{not json}", null)]
    public void LoggedInReadsAuthStatus(string output, bool? expected) => Assert.Equal(expected, ClaudeSetup.LoggedIn(output));

    [Fact]
    public void SignInCommandQuotesThePath() =>
        Assert.Equal(@"& 'C:\Users\O''Neil\.local\bin\claude.exe' auth login", ClaudeSetup.SignInCommand(@"C:\Users\O'Neil\.local\bin\claude.exe"));

    [Theory]
    [InlineData("Not enough free disk space for the speech model. It needs about 900 MB on C:\\.", "disk_space")]
    [InlineData("Speech could not start because a Windows library is missing. Install the Microsoft Visual C++ Redistributable", "runtime_missing")]
    [InlineData("The speech model download was damaged. Try again.", "bad_download")]
    [InlineData("The speech model download has the wrong size (1 of 2 bytes). Try again.", "bad_download")]
    [InlineData("The speech model archive is missing files. Try again.", "bad_archive")]
    [InlineData("Another speech download is running. Wait for it or cancel it first.", "busy")]
    [InlineData("something else", "other")]
    public void SpeechFailureKinds(string message, string kind) => Assert.Equal(kind, SpeechModels.FailureKind(message));
}
