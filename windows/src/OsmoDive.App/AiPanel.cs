using System.Windows;
using System.Windows.Controls;
using OsmoDive.Core;

namespace OsmoDive.App;

/// <summary>
/// The AI part of settings and the welcome window: the Claude plan, a local model, or an API key. The Claude plan applies
/// as soon as it is picked. A server applies only with "Use this model", so a half-filled form never replaces a working AI.
/// </summary>
internal sealed class AiPanel : StackPanel
{
    private readonly Main main;
    private ModelKind picked;
    private readonly TextBlock state = new() { TextWrapping = TextWrapping.Wrap, Margin = new Thickness(0, 8, 0, 0) };
    private readonly TextBlock problem = new() { TextWrapping = TextWrapping.Wrap, Foreground = Look.Warn, Margin = new Thickness(0, 8, 0, 0), Visibility = Visibility.Collapsed };
    private readonly StackPanel claude = new();
    private readonly StackPanel server = new();
    private readonly StackPanel keyRows = new();
    private readonly WrapPanel presets = new() { Margin = new Thickness(0, 4, 0, 0) };
    private readonly TextBox address = new() { Padding = new Thickness(6, 4, 6, 4) };
    private readonly PasswordBox key = new() { Padding = new Thickness(6, 4, 6, 4) };
    private readonly ComboBox model = new() { IsEditable = true };
    private readonly ComboBox strong = new() { IsEditable = true };
    private readonly Button setUp = Plain("Set up Claude Code");

    public AiPanel(Main main)
    {
        this.main = main;
        var saved = main.Settings.Model;
        picked = saved.Kind;
        Children.Add(SettingsWindow.Chips("ai", new[] { "Claude plan", "Local model", "API key" },
            picked == ModelKind.Local ? 1 : picked == ModelKind.Api ? 2 : 0,
            i => Pick(i == 1 ? ModelKind.Local : i == 2 ? ModelKind.Api : ModelKind.Claude)));

        var link = new TextBlock { Margin = new Thickness(0, 6, 0, 0) };
        var h = new System.Windows.Documents.Hyperlink(new System.Windows.Documents.Run("How to install Claude Code for Windows")) { Foreground = Look.Accent };
        h.Click += (_, _) => Apps.Shell("https://code.claude.com/docs/en/setup");
        link.Inlines.Add(h);
        claude.Children.Add(link);
        setUp.Click += (_, _) => main.Engine.OpenClaudeSetup();
        claude.Children.Add(setUp);

        server.Children.Add(presets);
        server.Children.Add(Label("Server address"));
        server.Children.Add(address);
        keyRows.Children.Add(Label("API key (saved encrypted on this PC, leave empty to keep the saved one)"));
        keyRows.Children.Add(key);
        var forget = Plain("Forget the saved key");
        forget.Click += (_, _) => Forget();
        keyRows.Children.Add(forget);
        server.Children.Add(keyRows);
        server.Children.Add(Label("Model"));
        server.Children.Add(model);
        server.Children.Add(Label("Stronger model for hard requests (optional)"));
        server.Children.Add(strong);
        var list = Plain("List models");
        list.Click += async (_, _) => await ListModels(list);
        server.Children.Add(list);
        var use = Plain("Use this model");
        use.BorderBrush = Look.Accent;
        use.Click += (_, _) => Use();
        server.Children.Add(use);
        server.Children.Add(SettingsWindow.Note("Your requests and the names of controls on screen go to this server. With a local model they stay on this PC. An API key is billed by its provider."));

        Children.Add(claude);
        Children.Add(server);
        Children.Add(problem);
        Children.Add(state);
        var check = Plain("Check again");
        check.Click += (_, _) => _ = main.Engine.CheckAi();
        Children.Add(check);

        if (saved.Kind is ModelKind.Local or ModelKind.Api) { address.Text = saved.Address; model.Text = saved.Model; strong.Text = saved.Strong; }
        Show(picked);
    }

    private static Button Plain(string text) => new() { Content = text, HorizontalAlignment = HorizontalAlignment.Left, Margin = new Thickness(0, 8, 0, 0) };

    private static TextBlock Label(string text) => new() { Text = text, Foreground = Look.Soft, TextWrapping = TextWrapping.Wrap, Margin = new Thickness(0, 8, 0, 4) };

    private void Pick(ModelKind kind)
    {
        if (kind == picked) return;
        picked = kind;
        var saved = main.Settings.Model;
        var same = saved.Kind == kind;
        address.Text = same ? saved.Address : ModelChoice.Presets.FirstOrDefault(p => p.Kind == kind).Address ?? "";
        model.Items.Clear(); strong.Items.Clear(); key.Clear();
        model.Text = same ? saved.Model : "";
        strong.Text = same ? saved.Strong : "";
        Show(kind);
        if (kind == ModelKind.Claude && !same) Apply(new ModelChoice(ModelKind.Claude));
        Refresh();
    }

    private void Show(ModelKind kind)
    {
        claude.Visibility = kind == ModelKind.Claude ? Visibility.Visible : Visibility.Collapsed;
        server.Visibility = kind == ModelKind.Claude ? Visibility.Collapsed : Visibility.Visible;
        keyRows.Visibility = kind == ModelKind.Api ? Visibility.Visible : Visibility.Collapsed;
        problem.Visibility = Visibility.Collapsed;
        presets.Children.Clear();
        foreach (var p in ModelChoice.Presets.Where(p => p.Kind == kind))
        {
            var b = new Button { Content = p.Name, Margin = new Thickness(0, 0, 6, 6) };
            // A typed key belongs to the server it was typed for, so another server starts empty.
            b.Click += (_, _) => { address.Text = p.Address; key.Clear(); model.Items.Clear(); strong.Items.Clear(); model.Text = strong.Text = ""; };
            presets.Children.Add(b);
        }
    }

    private ModelChoice Form() => new(picked, address.Text.Trim(), model.Text.Trim(), strong.Text.Trim());

    private void Say(string? text)
    {
        problem.Text = text ?? "";
        problem.Visibility = text is null ? Visibility.Collapsed : Visibility.Visible;
    }

    private async Task ListModels(Button button)
    {
        Say(null);
        button.IsEnabled = false;
        try
        {
            var choice = Form();
            var url = choice.Server();
            var secret = choice.Kind != ModelKind.Api ? null : key.Password.Trim() is { Length: > 0 } typed ? typed : Secrets.Store.Get(choice.KeyName!);
            var names = await ServerSession.Models(url, secret);
            if (picked != choice.Kind || address.Text.Trim() != choice.Address) return;
            var (first, second) = (model.Text, strong.Text);
            model.Items.Clear(); strong.Items.Clear();
            foreach (var n in names) { model.Items.Add(n); strong.Items.Add(n); }
            model.Text = first.Length > 0 || names.Count == 0 ? first : names[0];
            strong.Text = second;
            if (names.Count == 0) Say(choice.Kind == ModelKind.Local ? "The server has no models yet. Download one in Ollama or LM Studio." : "The server listed no models. Type the model name.");
        }
        catch (BrainError e) { Say(e.Message); }
        catch (Exception e) { Native.Log("list models", e); Say("The server did not list its models. Type the model name."); }
        finally { button.IsEnabled = true; }
    }

    private void Use()
    {
        Say(null);
        try
        {
            var choice = Form();
            choice.Server();
            if (choice.Model.Length == 0) { Say("Choose a model first."); return; }
            // The same choice again must not stop a running request.
            if (choice == main.Settings.Model && key.Password.Trim().Length == 0) { _ = main.Engine.CheckAi(); return; }
            if (choice.Kind == ModelKind.Api)
            {
                if (key.Password.Trim() is { Length: > 0 } typed) Secrets.Store.Set(choice.KeyName!, typed);
                else if (Secrets.Store.Get(choice.KeyName!) is null) { Say(AiCheck.NoKeyText); return; }
            }
            key.Clear();
            Apply(choice);
        }
        catch (BrainError e) { Say(e.Message); }
        catch (Exception e) { Native.Log("save key", e); Say("The key could not be saved on this PC."); }
    }

    private void Forget()
    {
        Say(null);
        key.Clear();
        if (Form().KeyName is not { } name) return;
        Secrets.Store.Delete(name);
        if (main.Settings.Model.Kind == ModelKind.Api && main.Settings.Model.KeyName == name) main.Engine.ApplyModel();
    }

    private void Apply(ModelChoice choice)
    {
        main.Settings.Model = choice;
        main.Save();
        main.Engine.ApplyModel();
    }

    public void Refresh()
    {
        var e = main.Engine;
        var checking = e.AiStatus.StartsWith("Checking", StringComparison.Ordinal);
        var inUse = picked == main.Settings.Model.Kind;
        state.Text = inUse ? e.AiStatus : "In use now: " + e.AiStatus;
        state.Foreground = !inUse || checking ? Look.Soft : e.AiReady ? Look.Good : Look.Warn;
        setUp.Visibility = !inUse || e.AiReady || checking ? Visibility.Collapsed : Visibility.Visible;
    }
}
