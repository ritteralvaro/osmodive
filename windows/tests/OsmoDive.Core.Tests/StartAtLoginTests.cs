using OsmoDive.Core;
using Xunit;

namespace OsmoDive.Core.Tests;

public class StartAtLoginTests
{
    private const string Temp = @"C:\Users\me\AppData\Local\Temp\";

    [Fact]
    public void CommandQuotesThePath() => Assert.Equal("\"C:\\My Apps\\OsmoDive.exe\"", StartAtLogin.Command(@"C:\My Apps\OsmoDive.exe"));

    [Theory]
    [InlineData(null, false)]
    [InlineData(new byte[] { 2, 0, 0 }, false)]
    [InlineData(new byte[] { 3, 0, 0 }, true)]
    public void TaskManagerOffIsSeen(byte[]? value, bool off) => Assert.Equal(off, StartAtLogin.Disabled(value));

    [Theory]
    [InlineData(@"C:\Apps\OsmoDive\OsmoDive.exe", true)]
    [InlineData(@"C:\Users\me\AppData\Local\Temp\zip1\OsmoDive.exe", false)]
    [InlineData(@"C:\code\windows\src\OsmoDive.App\bin\Debug\net10.0\OsmoDive.exe", false)]
    [InlineData(@"C:\Program Files\dotnet\dotnet.exe", false)]
    public void OnlyAKeptCopyRegisters(string exe, bool yes) => Assert.Equal(yes, StartAtLogin.Registrable(exe, Temp));
}
