namespace OsmoDive.Core;

/// <summary>Whether a local server or an API key is set up well enough to use. It never sends a paid request: only the model list.</summary>
public static class AiCheck
{
    public const string NoKeyText = "Paste the API key for this server first.";

    public static async Task<(bool Ready, string Text)> Server(ModelChoice choice, string? key, HttpMessageHandler? handler = null)
    {
        try
        {
            var url = choice.Server();
            var local = choice.Kind == ModelKind.Local;
            if (!local && string.IsNullOrEmpty(key)) return (false, NoKeyText);
            if (string.IsNullOrWhiteSpace(choice.Model)) return (false, "Choose a model first.");
            var ready = $"Ready to use {choice.Model} on {url.Host}.";
            try { await ServerSession.Models(url, local ? null : key, handler).ConfigureAwait(false); }
            catch (BrainError e) when (!local && e.Code == "brain_other")
            {
                // Some servers list no models. The first request then shows any problem.
                return (true, ready + " The server did not list its models, so the first request is the test.");
            }
            return (true, ready);
        }
        catch (BrainError e) { return (false, e.Message); }
        catch (Exception) { return (false, "The server did not answer as expected."); }
    }
}
