$ErrorActionPreference='Stop'
Add-Type -AssemblyName PresentationFramework,PresentationCore,WindowsBase
function Alert($m,$title='VALORANT FIX X') { [void][System.Windows.MessageBox]::Show([string]$m,$title) }
try {
 $principal=New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
 if(-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
   try { Start-Process -FilePath $env:VFX_EXE -Verb RunAs -ErrorAction Stop } catch { Alert 'Administrator permission is required for registry repair. / Sono necessari i permessi di amministratore.' }; return
 }
 $xml=[Text.Encoding]::UTF8.GetString([Convert]::FromBase64String('__XAML_PAYLOAD__'))
 $reader=New-Object System.Xml.XmlNodeReader ([xml]$xml)
 $w=[Windows.Markup.XamlReader]::Load($reader)
 try {
  Add-Type -AssemblyName System.Drawing
  $appIcon=[System.Drawing.Icon]::ExtractAssociatedIcon($env:VFX_EXE)
  if($appIcon){try{$source=[System.Windows.Interop.Imaging]::CreateBitmapSourceFromHIcon($appIcon.Handle,[System.Windows.Int32Rect]::Empty,[System.Windows.Media.Imaging.BitmapSizeOptions]::FromEmptyOptions());$source.Freeze();$w.Icon=$source}finally{$appIcon.Dispose()}}
 } catch { }
 $ui=@{}; foreach($n in 'En','It','Subtitle','StatusTitle','StatusDetail','ScanTitle','RegistryStatus','VgcStatus','VgkStatus','VgcLabel','VgkLabel','Hint','Message','Primary','Scan','Launch','Report','Restore','Footer') { $ui[$n]=$w.FindName($n) }
 $script:lang='EN'; $script:state=$null; $script:pending=$false; $script:changedThisSession=$false; $script:action='scan'
 $sub='SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options'; $name='DevOverrideEnable'
 $base=[Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]::LocalMachine,[Microsoft.Win32.RegistryView]::Registry64)
 $folder=Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'DJ RUSSO\Valorant Fix X'
 $marker=Join-Path $folder 'restart-pending.txt'
 $boot=''; try { $boot=(Get-CimInstance Win32_OperatingSystem -ErrorAction Stop).LastBootUpTime.ToUniversalTime().ToString('o') } catch {}
 function T($en,$it) { if($script:lang -eq 'IT') { return $it }; return $en }
 function Confirm($m) { return ([System.Windows.MessageBox]::Show($w,$m,'VALORANT FIX X','YesNo','Question') -eq 'Yes') }
 function Info($m) { $ui.Message.Text=$m }
 function Guard([scriptblock]$job) { try { & $job } catch { Info ((T 'Error: ' 'Errore: ')+$_.Exception.Message); Alert $_.Exception.Message } }
 function Read-State {
  $k=$base.OpenSubKey($sub); if(-not $k) { throw 'IFEO registry key missing / Chiave IFEO assente.' }
  try { if($k.GetValueNames() -notcontains $name) { return [pscustomobject]@{Present=$false;Kind='';Value=$null} }; return [pscustomobject]@{Present=$true;Kind=$k.GetValueKind($name).ToString();Value=$k.GetValue($name,$null,[Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)} } finally { $k.Dispose() }
 }
 function Is-Correct($s) { return ($s.Present -and $s.Kind -eq 'DWord' -and $s.Value -eq 0) }
 function Get-Pending { if($script:changedThisSession){return $true}; if(-not (Test-Path -LiteralPath $marker)) { return $false }; $old=[IO.File]::ReadAllText($marker); if($boot -and $old -and $old -ne 'unknown' -and $boot -ne $old) { Remove-Item -LiteralPath $marker -ErrorAction SilentlyContinue; return $false }; return $true }
 function Set-Pending { [void][IO.Directory]::CreateDirectory($folder); $v=$boot; if(-not $v){$v='unknown'}; [IO.File]::WriteAllText($marker,$v); $script:pending=$true; $script:changedThisSession=$true }
 function Service-Text($n) { $s=Get-Service -Name $n -ErrorAction SilentlyContinue; if(-not $s){return (T 'Not detected' 'Non rilevato')}; switch ([string]$s.Status) { 'Running' {T 'Running' 'In esecuzione'} 'Stopped' {T 'Stopped' 'Arrestato'} 'StartPending' {T 'Starting' 'In avvio'} 'StopPending' {T 'Stopping' 'In arresto'} 'Paused' {T 'Paused' 'In pausa'} default {[string]$s.Status} } }
 function Scan-System {
  $script:state=Read-State; $script:pending=Get-Pending
  $ui.VgcStatus.Text=Service-Text 'vgc'; $ui.VgkStatus.Text=Service-Text 'vgk'
  if(-not $script:state.Present) { $ui.RegistryStatus.Text=T 'Missing' 'Assente' }
  elseif($script:state.Kind -ne 'DWord') { $ui.RegistryStatus.Text=T 'Unexpected type' 'Tipo inatteso' }
  else { $ui.RegistryStatus.Text=[string]$script:state.Value+' (DWORD)' }
  if($script:pending) { $script:action='restart'; $ui.StatusTitle.Text=T 'Restart required' 'Riavvio necessario'; $ui.StatusTitle.Foreground='#F9C66D'; $ui.StatusDetail.Text=T 'Save your work, restart Windows, then open this tool again.' 'Salva il lavoro, riavvia Windows e riapri il programma.'; $ui.Primary.Content=T 'Restart Windows' 'Riavvia Windows'; $ui.Primary.IsEnabled=$true }
  elseif(Is-Correct $script:state) { $script:action='launch'; $ui.StatusTitle.Text=T 'Registry configuration OK' 'Configurazione registro corretta'; $ui.StatusTitle.Foreground='#60DDB5'; $ui.StatusDetail.Text=T 'The targeted setting is already correct. No registry change is needed.' 'Il parametro controllato è già corretto. Nessuna modifica necessaria.'; $ui.Primary.Content=T 'Launch Riot Client as administrator' 'Avvia Riot Client come amministratore'; $ui.Primary.IsEnabled=$true }
  elseif($script:state.Present -and $script:state.Kind -ne 'DWord') { $script:action='scan'; $ui.StatusTitle.Text=T 'Manual review required' 'Verifica manuale necessaria'; $ui.StatusTitle.Foreground='#F9C66D'; $ui.StatusDetail.Text=T 'Unexpected registry type. This tool will not overwrite it.' 'Tipo di valore inatteso. Il programma non lo sovrascrive.'; $ui.Primary.Content=T 'Scan again' 'Analizza di nuovo'; $ui.Primary.IsEnabled=$true }
  else { $script:action='fix'; $ui.StatusTitle.Text=T 'Targeted repair available' 'Riparazione disponibile'; $ui.StatusTitle.Foreground='#FF8290'; $ui.StatusDetail.Text=T 'Apply the Riot support registry procedure. A backup will be saved first.' 'Applica la procedura del supporto Riot. Prima verrà salvato un backup.'; $ui.Primary.Content=T 'Repair and verify' 'Ripara e verifica'; $ui.Primary.IsEnabled=$true }
  $ui.Launch.IsEnabled=(-not $script:pending)
  $ui.Restore.IsEnabled=((Is-Correct $script:state) -and -not $script:pending -and [bool](Get-ChildItem -LiteralPath $folder -Filter 'backup-*.reg' -File -ErrorAction SilentlyContinue | Select-Object -First 1))
 }
 function Translate {
  $ui.En.Background=if($script:lang -eq 'EN'){'#A42C45'}else{'#253140'}; $ui.It.Background=if($script:lang -eq 'IT'){'#A42C45'}else{'#253140'}
  $ui.Subtitle.Text=T 'One targeted registry repair. No anti-cheat bypass.' 'Riparazione mirata del registro. Nessun bypass anticheat.'
  $ui.ScanTitle.Text=T 'SYSTEM CHECK' 'CONTROLLO SISTEMA'; $ui.VgcLabel.Text=T 'Vanguard service (vgc)' 'Servizio Vanguard (vgc)'; $ui.VgkLabel.Text=T 'Vanguard driver (vgk)' 'Driver Vanguard (vgk)'; $ui.Hint.Text=T 'Vanguard statuses are informational only. A stopped service does not prove a fault. This tool does not modify services.' 'Lo stato di Vanguard è solo informativo. Un servizio arrestato non dimostra un guasto. Il tool non modifica i servizi.'
  $ui.Scan.Content=T 'Scan again' 'Analizza'; $ui.Launch.Content=T 'Launch Riot' 'Avvia Riot'; $ui.Report.Content=T 'Save report' 'Salva report'; $ui.Restore.Content=T 'Restore' 'Ripristina'; $ui.Footer.Text=T 'Free independent tool - Not affiliated with Riot Games' 'Tool gratuito indipendente - Non affiliato a Riot Games'
  $ui.Message.Text=''; Scan-System
 }
 function Repair {
  $s=Read-State; if(Is-Correct $s){Scan-System;return}; if($s.Present -and $s.Kind -ne 'DWord'){throw 'Unexpected registry type / Tipo inatteso.'}
  if(-not (Confirm (T 'Set DevOverrideEnable to DWORD 0? The original value will be backed up. A Windows restart is required.' 'Impostare DevOverrideEnable a DWORD 0? Il valore originale verrà salvato. Serve riavviare Windows.'))){return}
  [void][IO.Directory]::CreateDirectory($folder)
  $backup=Join-Path $folder ('backup-'+(Get-Date -Format 'yyyyMMdd-HHmmss-fff')+'.reg')
  $line='"DevOverrideEnable"=-'; if($s.Present){$line='"DevOverrideEnable"=dword:'+('{0:x8}' -f ([int]$s.Value))}
  [IO.File]::WriteAllText($backup,"Windows Registry Editor Version 5.00`r`n`r`n[HKEY_LOCAL_MACHINE\$sub]`r`n$line`r`n",[Text.Encoding]::Unicode)
  $k=$base.OpenSubKey($sub,$true); if(-not $k){throw 'Registry write access failed / Accesso in scrittura negato.'}
  try { $k.SetValue($name,0,[Microsoft.Win32.RegistryValueKind]::DWord) } finally { $k.Dispose() }
  if(-not (Is-Correct (Read-State))){throw 'Verification failed / Verifica non riuscita.'}
  Set-Pending; Scan-System; Info ((T 'Repair verified. Backup: ' 'Riparazione verificata. Backup: ')+$backup)
 }
 function Restart-PC { if(-not $script:changedThisSession -and (Test-Path -LiteralPath $marker) -and (-not $boot -or [IO.File]::ReadAllText($marker) -eq 'unknown')) { if(Confirm (T 'Windows boot time could not be verified. Have you already restarted Windows after the repair?' 'Impossibile verificare il riavvio. Hai già riavviato Windows dopo la riparazione?')) { Remove-Item -LiteralPath $marker; Scan-System; return } }; if(Confirm (T 'Restart Windows now? Save all open work first.' 'Riavviare Windows ora? Salva prima tutti i lavori aperti.')) { & "$env:SystemRoot\System32\shutdown.exe" /r /t 0; if($LASTEXITCODE -ne 0){throw 'Restart failed / Riavvio non riuscito.'} } }
 function Launch-Riot {
  if(Get-Pending){Info (T 'Restart Windows first.' 'Riavvia prima Windows.');return}
  if(Get-Process RiotClientServices -ErrorAction SilentlyContinue){Info (T 'Close Riot Client completely, including its tray icon, then retry.' 'Chiudi completamente Riot Client, anche dalla barra delle applicazioni, poi riprova.');return}
  $paths=@(); $meta=Join-Path $env:ProgramData 'Riot Games\RiotClientInstalls.json'
  if(Test-Path -LiteralPath $meta){try{$j=Get-Content -LiteralPath $meta -Raw|ConvertFrom-Json;$paths+=@($j.rc_live,$j.rc_default)}catch{}}
  $paths+= (Join-Path $env:SystemDrive 'Riot Games\Riot Client\RiotClientServices.exe')
  $exe=$paths|Where-Object {$_ -and [IO.Path]::IsPathRooted($_) -and (Split-Path -Leaf $_) -eq 'RiotClientServices.exe' -and (Test-Path -LiteralPath $_ -PathType Leaf)}|Select-Object -First 1
  if(-not $exe){Info (T 'Client not found. Use its shortcut: Run as administrator.' 'Client non trovato. Usa il collegamento: Esegui come amministratore.');return}
  $sig=Get-AuthenticodeSignature -LiteralPath $exe
  if($sig.Status -ne 'Valid' -or $sig.SignerCertificate.Subject -notmatch 'Riot Games'){Info (T 'Riot signature could not be verified. Launch manually.' 'Firma Riot non verificata. Avvia manualmente.');return}
  Start-Process -FilePath $exe -Verb RunAs -ArgumentList '--launch-product=valorant','--launch-patchline=live'; Info (T 'Riot launch requested. Press Play if needed.' 'Avvio Riot richiesto. Premi Gioca se necessario.')
 }
 function Save-Report {
  $s=Read-State; $dlg=New-Object Microsoft.Win32.SaveFileDialog; $dlg.Filter='Text (*.txt)|*.txt'; $dlg.FileName='ValorantFixX-report-'+(Get-Date -Format 'yyyyMMdd-HHmmss')+'.txt'; if($dlg.ShowDialog($w) -ne $true){return}
  $lines=@('DJ RUSSO | VALORANT FIX X v1.0.1',(Get-Date -Format 'o'),('Windows: '+[Environment]::OSVersion.VersionString),('DevOverrideEnable: '+$(if($s.Present){$s.Kind+' '+($s.Value -join ',')}else{T 'Missing' 'Assente'})),('vgc: '+(Service-Text 'vgc')),('vgk: '+(Service-Text 'vgk')),((T 'Restart pending: ' 'Riavvio in attesa: ')+(Get-Pending)),(T 'Read-only diagnostics. No service modifications.' 'Diagnostica in sola lettura. Nessuna modifica ai servizi.'))
  [IO.File]::WriteAllLines($dlg.FileName,[string[]]$lines,[Text.Encoding]::UTF8); Info ((T 'Report saved: ' 'Report salvato: ')+$dlg.FileName)
 }
 function Restore-Backup {
  if(Get-Pending){return}; if(-not (Is-Correct (Read-State))){throw 'Current value is not DWORD 0 / Valore attuale diverso da DWORD 0.'}
  $file=Get-ChildItem -LiteralPath $folder -Filter 'backup-*.reg' -File|Sort-Object Name -Descending|Select-Object -First 1; if(-not $file){return}
  $content=[IO.File]::ReadAllText($file.FullName); $lines=@($content -split '\r?\n'|Where-Object {$_ -ne ''}); if($lines.Count -ne 3 -or $lines[0] -ne 'Windows Registry Editor Version 5.00' -or $lines[1] -ne "[HKEY_LOCAL_MACHINE\$sub]"){throw 'Invalid backup / Backup non valido.'}
  $delete=$lines[2] -eq '"DevOverrideEnable"=-'; $v=0; if(-not $delete){if($lines[2] -notmatch '^"DevOverrideEnable"=dword:([0-9a-fA-F]{8})$'){throw 'Invalid backup value / Valore backup non valido.'}; $v=[Convert]::ToInt32($Matches[1],16)}
  if(-not (Confirm (T ('Restore original registry value from '+$file.Name+'? This may bring the launch error back. Restart required.') ('Ripristinare il valore originale da '+$file.Name+'? Potrebbe ripresentarsi il problema. Serve riavviare.')))){return}
  $k=$base.OpenSubKey($sub,$true); if(-not $k){throw 'Registry write access failed.'}; try {if($delete){$k.DeleteValue($name,$false)}else{$k.SetValue($name,$v,[Microsoft.Win32.RegistryValueKind]::DWord)}}finally{$k.Dispose()}
  $check=Read-State; if(($delete -and $check.Present) -or (-not $delete -and (-not $check.Present -or $check.Kind -ne 'DWord' -or $check.Value -ne $v))){throw 'Restore verification failed / Verifica ripristino fallita.'}
  Set-Pending; Scan-System; Info (T 'Original value restored and verified.' 'Valore originale ripristinato e verificato.')
 }
 $ui.En.Add_Click({Guard {$script:lang='EN';Translate}}); $ui.It.Add_Click({Guard {$script:lang='IT';Translate}})
 $ui.Scan.Add_Click({Guard {Info '';Scan-System}}); $ui.Launch.Add_Click({Guard {Launch-Riot}}); $ui.Report.Add_Click({Guard {Save-Report}}); $ui.Restore.Add_Click({Guard {Restore-Backup}})
 $ui.Primary.Add_Click({Guard {switch($script:action){'fix'{Repair}'restart'{Restart-PC}'launch'{Launch-Riot}default{Scan-System}}}})
 Translate; [void]$w.ShowDialog(); $base.Dispose()
} catch { Alert $_.Exception.Message }
