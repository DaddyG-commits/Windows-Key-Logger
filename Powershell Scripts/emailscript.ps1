Param(
    [String]$Att,
    [String]$Subj,
    [String]$Body
)

Function Send-Email {
    Param(
        [Parameter(Mandatory = $true)]
        [String]$To,
        [Parameter(Mandatory = $true)]
        [String]$From,
        [Parameter(Mandatory = $true)]
        [String]$Password,
        [Parameter(Mandatory = $true)]
        [String]$Subject,
        [Parameter(Mandatory = $true)]
        [String]$Body,
        [Parameter(Mandatory = $true)]
        [String]$attachment
    )

    $validFiles = @()
    $tcp = $null
    $ssl = $null
    $reader = $null
    $writer = $null

    try {
        $Srv = "smtp.gmail.com"

        if (-not [string]::IsNullOrWhiteSpace($attachment) -and ($attachment -ne "none")) {
            try {
                $Attachments = $attachment -split "::"
                ForEach ($val in $Attachments) {
                    $trimmed = $val.Trim()
                    if (-not [string]::IsNullOrWhiteSpace($trimmed) -and ($trimmed -ne "none") -and (Test-Path -LiteralPath $trimmed -PathType Leaf)) {
                        $validFiles += $trimmed
                    }
                }
            }
            catch {
                exit 2
            }
        }

        $tcp = New-Object System.Net.Sockets.TcpClient($Srv, 465)
        $ssl = New-Object System.Net.Security.SslStream($tcp.GetStream(), $false)
        $ssl.AuthenticateAsClient($Srv)

        $reader = New-Object System.IO.StreamReader($ssl, [System.Text.Encoding]::ASCII)
        $writer = New-Object System.IO.StreamWriter($ssl, [System.Text.Encoding]::ASCII)
        $writer.NewLine = "`r`n"
        $writer.AutoFlush = $true

        $null = $reader.ReadLine()
        $writer.WriteLine("EHLO localhost")
        while (($line = $reader.ReadLine()) -match "^250-") { }

        $writer.WriteLine("AUTH LOGIN")
        if ($reader.ReadLine() -notmatch "^334") { throw "AUTH LOGIN rejected" }

        $writer.WriteLine([Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes($From)))
        if ($reader.ReadLine() -notmatch "^334") { throw "Username rejected" }

        $writer.WriteLine([Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes($Password)))
        if ($reader.ReadLine() -notmatch "^235") { throw "Password rejected" }

        $writer.WriteLine("MAIL FROM:<$From>")
        if ($reader.ReadLine() -notmatch "^250") { throw "MAIL FROM rejected" }

        $writer.WriteLine("RCPT TO:<$To>")
        if ($reader.ReadLine() -notmatch "^250") { throw "RCPT TO rejected" }

        $writer.WriteLine("DATA")
        if ($reader.ReadLine() -notmatch "^354") { throw "DATA rejected" }

        $escapedBody = ($Body -replace "`r?`n", "`r`n") -replace "(?m)^\.", ".."

        if ($validFiles.Count -gt 0) {
            $boundary = "====_Boundary_" + [Guid]::NewGuid().ToString("N") + "===="
            $sb = New-Object System.Text.StringBuilder
            [void]$sb.Append("From: $From`r`nTo: $To`r`nSubject: $Subject`r`nMIME-Version: 1.0`r`nContent-Type: multipart/mixed; boundary=`"$boundary`"`r`n`r`n")
            [void]$sb.Append("--$boundary`r`nContent-Type: text/plain; charset=utf-8`r`nContent-Transfer-Encoding: 8bit`r`n`r`n$escapedBody`r`n`r`n")

            foreach ($filePath in $validFiles) {
                $fileName = [System.IO.Path]::GetFileName($filePath)
                $b64 = [Convert]::ToBase64String([System.IO.File]::ReadAllBytes($filePath))
                $wrapped = ($b64 -replace "(.{76})", "`$1`r`n").TrimEnd("`r", "`n")
                [void]$sb.Append("--$boundary`r`nContent-Type: application/octet-stream; name=`"$fileName`"`r`nContent-Transfer-Encoding: base64`r`nContent-Disposition: attachment; filename=`"$fileName`"`r`n`r`n$wrapped`r`n`r`n")
            }

            [void]$sb.Append("--$boundary--`r`n.")
            $writer.WriteLine($sb.ToString())
        }
        else {
            $msgText = "From: $From`r`nTo: $To`r`nSubject: $Subject`r`nContent-Type: text/plain; charset=utf-8`r`n`r`n$escapedBody`r`n."
            $writer.WriteLine($msgText)
        }

        if ($reader.ReadLine() -notmatch "^250") { throw "DATA send failed" }

        $writer.WriteLine("QUIT")
        $null = $reader.ReadLine()

        Remove-Variable -Name Password -ErrorAction SilentlyContinue
        exit 7
    }
    catch {
        exit 3
    }
    finally {
        if ($null -ne $writer) { $writer.Dispose() }
        if ($null -ne $reader) { $reader.Dispose() }
        if ($null -ne $ssl) { $ssl.Dispose() }
        if ($null -ne $tcp) { $tcp.Dispose() }
    }
}

try {
    Send-Email `
        -attachment $Att `
        -To "dennisbed1234@gmail.com" `
        -Body $Body `
        -Subject $Subj `
        -Password "kmbxfgncmmojdqod" `
        -From "dennisbed1234@gmail.com"
}
catch {
    exit 4
}
