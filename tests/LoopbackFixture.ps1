# Bind port zero once, in the test process. The worker receives the live
# listener, not a port number to race another process for.
function Start-LoopbackFixture {
    [CmdletBinding()]
    param(
        [ValidateSet('http','https','socks5','socks5h')] [string]$Scheme = 'http',
        [Net.IPAddress]$Address = [Net.IPAddress]::Loopback,
        [byte[]]$Reply = $null,
        [int]$FragmentDelayMs = 0,
        [int]$ResponseDelayMs = 0
    )
    if ($null -eq $Reply) {
        if ($Scheme -like 'socks*') { $Reply = [byte[]](5, 0) }
        else { $Reply = [Text.Encoding]::ASCII.GetBytes("HTTP/1.1 200 Connection Established`r`n`r`n") }
    }
    $listener = [Net.Sockets.TcpListener]::new($Address, 0)
    $requests = [Collections.Concurrent.ConcurrentQueue[string]]::new()
    $worker = [powershell]::Create()
    $ready = [Threading.ManualResetEventSlim]::new()
    try {
        $listener.Start()
        $serve = {
            param($server, $ready, $scheme, $reply, $fragmentDelay, $responseDelay, $requests)
            $ErrorActionPreference = 'Stop'
            $ready.Set()
            while ($true) {
                try { $client = $server.AcceptTcpClient() }
                catch { break } # Stop() interrupts AcceptTcpClient.
                try {
                    $stream = $client.GetStream()
                    $stream.ReadTimeout = 3000
                    $buffer = New-Object byte[] 8192
                    $length = 0
                    do {
                        $read = $stream.Read($buffer, $length, $buffer.Length - $length)
                        if ($read -le 0) { break }
                        $length += $read
                        if ($scheme -eq 'https') { break } # plaintext reply to TLS ClientHello
                        if ($scheme -like 'socks*' -and $length -ge 3) { break }
                        if ($scheme -eq 'http' -and [Text.Encoding]::ASCII.GetString($buffer,0,$length).Contains("`r`n`r`n")) { break }
                    } while ($length -lt $buffer.Length)
                    if ($length -eq 0) { continue }
                    if ($scheme -eq 'http') { $requests.Enqueue([Text.Encoding]::ASCII.GetString($buffer,0,$length)) }
                    else { $requests.Enqueue([BitConverter]::ToString($buffer,0,$length)) }
                    if ($responseDelay) { [Threading.Thread]::Sleep($responseDelay) }
                    if ($fragmentDelay) {
                        foreach ($byte in $reply) {
                            $stream.WriteByte($byte)
                            [Threading.Thread]::Sleep($fragmentDelay)
                        }
                    } else { $stream.Write($reply,0,$reply.Length) }
                } catch [IO.IOException] {
                    # Expected when a timeout or TLS rejection closes the socket.
                } finally { $client.Dispose() }
            }
        }
        $null = $worker.AddScript($serve.ToString()).AddArgument($listener).AddArgument($ready).AddArgument($Scheme).AddArgument($Reply).AddArgument($FragmentDelayMs).AddArgument($ResponseDelayMs).AddArgument($requests)
        $pending = $worker.BeginInvoke()
        if (-not $ready.Wait(5000)) { throw 'Loopback worker failed to start.' }
        $port = $listener.LocalEndpoint.Port
        $uri = [UriBuilder]::new($Scheme, $Address.ToString(), $port).Uri
        return [pscustomobject]@{
            Listener = $listener; Worker = $worker; Pending = $pending; Requests = $requests
            Candidate = [pscustomobject]@{ Uri = $uri; Source = 'fixture'; Sources = @('fixture'); Port = $port }
        }
    } catch {
        $listener.Stop()
        $worker.Dispose()
        throw
    } finally { $ready.Dispose() }
}

function Stop-LoopbackFixture($Fixture) {
    $Fixture.Listener.Stop()
    try {
        $null = $Fixture.Worker.EndInvoke($Fixture.Pending)
        if ($Fixture.Worker.HadErrors) { throw $Fixture.Worker.Streams.Error[0] }
    } finally { $Fixture.Worker.Dispose() }
}
