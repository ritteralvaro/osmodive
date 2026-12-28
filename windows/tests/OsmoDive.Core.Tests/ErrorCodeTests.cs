using System.Net;
using System.Text;

namespace OsmoDive.Core.Tests;

// The twin of Tests/DiveCoreTests/ErrorCodeTests.swift.
public class ErrorCodeTests
{
    private sealed class Answer(int status) : HttpMessageHandler
    {
        protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellationToken) =>
            Task.FromResult(new HttpResponseMessage((HttpStatusCode)status) { Content = new StringContent("", Encoding.UTF8, "text/event-stream") });
    }

    [Fact]
    public void ErrorCodeIsOnlyAFixedWord()
    {
        Assert.Contains("error_code", Analytics.Events["osmodive_task"]);
        Assert.Equal("claude_signed_out", Analytics.Clean("error_code", "claude_signed_out"));
        // A message, a path, a made-up word or anything from the owner never passes, even when it looks like a code.
        foreach (var bad in new object?[] { "Claude: Please run /login", @"C:\Users\someone", "send_anna_a_message", "CLAUDE_SIGNED_OUT", "", 3, null })
            Assert.Null(Analytics.Clean("error_code", bad));
        var p = Analytics.Payload("osmodive_task", new Dictionary<string, object?> { ["outcome"] = "failed", ["error_kind"] = "BrainError", ["error_code"] = "api_limit" }, "i", "windows", "1")!;
        Assert.Equal("api_limit", (string?)p["properties"]!["error_code"]);
        var e = Analytics.Payload("osmodive_error", new Dictionary<string, object?> { ["error_type"] = "x", ["error_code"] = "api_limit" }, "i", "windows", "1")!;
        Assert.Null(e["properties"]!["error_code"]);
        foreach (var code in Analytics.ErrorCodes)
            Assert.True(code.Length <= 40 && code.All(c => c is (>= 'a' and <= 'z') or (>= '0' and <= '9') or '_'), code);
    }

    [Fact]
    public void ClaudeFailuresSayWhatToDo()
    {
        foreach (var signedOut in new[] { "Please run /login to sign in again.", "Invalid API key · Please run /login", "OAuth token has been revoked" })
        {
            var e = ClaudeSession.Failure(signedOut);
            Assert.Equal("claude_signed_out", e.Code); Assert.False(e.CanRetry); Assert.Contains("/login", e.Message);
        }
        foreach (var used in new[] { "You've hit your session limit · resets 5pm", "Credit balance is too low" })
        {
            var e = ClaudeSession.Failure(used);
            Assert.Equal("claude_limit", e.Code); Assert.False(e.CanRetry);
        }
        Assert.Equal("claude_server", ClaudeSession.Failure("API Error: 529 overloaded_error").Code);
        var other = ClaudeSession.Failure("Something new");
        Assert.Equal("claude_error", other.Code); Assert.True(other.CanRetry); Assert.Equal("Claude: Something new", other.Message);
        Assert.True(Analytics.ErrorCodes.Contains(new BrainError("x").Code));
    }

    [Fact]
    public void AnExitThatSpeaksOfSigningInIsNotRetried()
    {
        var t = new Tail();
        Assert.False(t.SignedOut);
        t.Add("Error: Invalid API key. Please run /login");
        Assert.True(t.SignedOut);
    }

    [Fact]
    public async Task ServerRefusalsAreNotRetried()
    {
        foreach (var (status, code) in new[] { (401, "api_key_rejected"), (402, "api_no_credit"), (404, "api_no_model"), (429, "api_limit") })
        {
            var s = new ServerSession(new Uri("https://refuse.test/v1"), "m", "k", false, handler: new Answer(status));
            var e = await Assert.ThrowsAsync<BrainError>(async () => { await foreach (var _ in s.Lines("hi")) { } });
            Assert.Equal(code, e.Code); Assert.False(e.CanRetry);
        }
        var busy = new ServerSession(new Uri("https://refuse.test/v1"), "m", "k", false, handler: new Answer(500));
        var b = await Assert.ThrowsAsync<BrainError>(async () => { await foreach (var _ in busy.Lines("hi")) { } });
        Assert.Equal("api_http_error", b.Code); Assert.True(b.CanRetry);
    }
}
