param(
  [string]$Source = 'D:\tmp\temp\saymo-qa\figma-png',
  [string]$Out = 'screens\figma',
  [int]$Width = 390
)
Add-Type -AssemblyName System.Drawing
$pairs = @{
  'launch-227-1922' = 'launch-227-1922'
  'auth-sign-in' = 'auth-sign-in'
  'auth-sign-up' = 'auth-sign-up'
  'auth-verification' = 'auth-verification'
  'auth-forgot' = 'auth-forgot'
  'auth-reset' = 'auth-reset'
  'auth-error' = 'auth-error'
  'home-new-user' = 'home-new-user'
  'home-expired' = 'home-expired'
  'subscription-choise' = 'subscription-choise'
  'trial-lesson-01' = 'trial-lesson-01'
  'trial-attach-popup' = 'trial-attach-popup'
  'trial-lesson-02' = 'trial-lesson-02'
  'trial-lesson-03' = 'trial-lesson-03'
  'trial-finished-popup' = 'trial-finished-popup'
  'trial-difficulty' = 'trial-difficulty'
  'trial-submit-answer' = 'trial-submit-answer'
  'tutorial-lesson-completion' = 'tutorial-lesson-completion'
  'tutorial-restart' = 'tutorial-restart'
  'tutorial-creative' = 'tutorial-creative'
  'settings' = 'settings'
  'settings-personal' = 'settings-personal'
  'settings-personal-edit' = 'settings-personal-edit'
  'settings-program' = 'settings-program'
  'settings-difficulty' = 'settings-difficulty'
  'settings-security' = 'settings-security'
  'settings-email' = 'settings-email'
  'settings-password' = 'settings-password'
  'settings-verification' = 'settings-verification'
  'settings-subscription' = 'settings-subscription'
  'settings-subscription-change' = 'settings-subscription-change'
  'settings-payments' = 'settings-payments'
  'settings-subscription-upgrade' = 'settings-subscription-upgrade'
  'settings-subscription-downgrade' = 'settings-subscription-downgrade'
  'settings-subscription-completed' = 'settings-subscription-completed'
  'settings-subscription-updated' = 'settings-subscription-updated'
  'loading' = 'loading'
  'loading-payment-b' = 'loading-payment-b'
}
New-Item -ItemType Directory -Force $Out | Out-Null
$missing = @()
foreach ($name in $pairs.Keys) {
  $src = Join-Path $Source ($name + '.png')
  if (-not (Test-Path $src)) { $missing += $name; continue }
  $img = New-Object System.Drawing.Bitmap($src)
  $h = [int]($Width * $img.Height / $img.Width)
  $dst = New-Object System.Drawing.Bitmap($Width, $h)
  $g = [System.Drawing.Graphics]::FromImage($dst)
  $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $g.DrawImage($img, 0, 0, $Width, $h)
  $dst.Save((Join-Path $Out ($name + '.png')), [System.Drawing.Imaging.ImageFormat]::Png)
  $g.Dispose(); $dst.Dispose(); $img.Dispose()
}
"copied: $($pairs.Count - $missing.Count)"
if ($missing.Count) { "missing: $($missing -join ', ')" }
