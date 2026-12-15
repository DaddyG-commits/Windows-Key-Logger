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

    $Msg = $null
    $Client = $null

    try {
        $Msg = New-Object System.Net.Mail.MailMessage($From, $To, $Subject, $Body)
        $Srv = "smtp.gmail.com"

        if (-not [string]::IsNullOrWhiteSpace($attachment)) {
            try {
                $Attachments = $attachment -split "::"
                ForEach ($val in $Attachments) {
                    $trimmed = $val.Trim()
                    if (-not [string]::IsNullOrWhiteSpace($trimmed) -and (Test-Path -LiteralPath $trimmed -PathType Leaf)) {
                        $attch = New-Object System.Net.Mail.Attachment($trimmed)
                        $Msg.Attachments.Add($attch)
                    }
                }
            }
            catch {
                exit 2
            }
        }

        $Client = New-Object System.Net.Mail.SmtpClient($Srv, 587)
        $Client.EnableSsl = $true
        $Client.Credentials = New-Object System.Net.NetworkCredential($From, $Password)
        $Client.Send($Msg)

        Remove-Variable -Name Password -ErrorAction SilentlyContinue
        exit 7
    }
    catch {
        exit 3
    }
    finally {
        if ($null -ne $Msg) {
            $Msg.Dispose()
        }
        if ($null -ne $Client) {
            $Client.Dispose()
        }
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
