// Temporary test child: no network, no application installation required.
using System;
using System.Diagnostics;
using System.IO;
using System.Text;
using System.Threading;

static class LauncherProbe {
    static void Main(string[] args) {
        string path = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "child.txt");
        string proxy = Environment.GetEnvironmentVariable("HTTP_PROXY");
        bool sameProxy = proxy == Environment.GetEnvironmentVariable("HTTPS_PROXY")
                      && proxy == Environment.GetEnvironmentVariable("ALL_PROXY");
        string[] bypass = (Environment.GetEnvironmentVariable("NO_PROXY") ?? "").Split(',');
        using (var output = new StreamWriter(path, false, new UTF8Encoding(false))) {
            output.WriteLine(Process.GetCurrentProcess().Id);
            output.WriteLine(sameProxy && proxy != null && proxy.StartsWith("http://127.0.0.1:") ? proxy : "missing");
            output.WriteLine(Array.IndexOf(bypass, "localhost") >= 0 && Array.IndexOf(bypass, "::1") >= 0);
            foreach (var arg in args) output.WriteLine(Convert.ToBase64String(Encoding.UTF8.GetBytes(arg)));
        }
        // Wait for the parent to observe this PID; never depend on a fixed
        // startup delay on a busy runner, and still self-exit if it crashes.
        string signal = Path.Combine(AppDomain.CurrentDomain.BaseDirectory,
                                     "observed-" + Process.GetCurrentProcess().Id);
        for (int i = 0; i < 500 && !File.Exists(signal); i++) Thread.Sleep(10);
    }
}
