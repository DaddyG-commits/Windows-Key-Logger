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

    try {
        $Msg = New-Object System.Net.Mail.MailMessage($From, $To, $Subject, $Body)
        $Srv = "smtp.gmail.com"

        if (-not [string]::IsNullOrWhiteSpace($attachment)) {
            try {
                $Attachments = $attachment -split "::"
                ForEach ($val in $Attachments) {
                    if (-not [string]::IsNullOrWhiteSpace($val)) {
                        $attch = New-Object System.Net.Mail.Attachment($val)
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
        $Client.Credentials = New-Object System.Net.NetworkCredential($From.Split("@")[0], $Password)
        $Client.Send($Msg)
        Remove-Variable -Name Client -ErrorAction SilentlyContinue
        Remove-Variable -Name Password -ErrorAction SilentlyContinue
        exit 7
    }
    catch {
        exit 3
    }
}

try {
    Send-Email `
        -attachment $Att `
        -To "dennisbed1234@gmail.com" `
        -Body $Body `
        -Subject $Subj `
        -Password "your-16-char-app-password" `
        -From "dennisbed1234@gmail.com"
}
catch {
    exit 4
}
