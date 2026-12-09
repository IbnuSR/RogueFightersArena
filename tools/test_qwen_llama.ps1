$k=(Get-Content 'C:\Users\MyBook SAGA 10\.cline\9router_key.txt').Trim()
$b='http://localhost:20128/v1/chat/completions'
$h=@{'Authorization'="Bearer $k";'Content-Type'='application/json'}

$models=@(
'cf/@cf/qwen/qwen2.5-coder-32b-instruct',
'cf/@cf/meta/llama-3.3-70b-instruct-fp8-fast',
'cf/@cf/openai/gpt-oss-20b',
'cf/@cf/openai/gpt-oss-120b'
)

foreach($m in $models){
  $j=@{model=$m;messages=@(@{role='user';content='Tes. Jawab: OK.'});stream=$false}|ConvertTo-Json
  $sw=[diagnostics.stopwatch]::StartNew()
  try{
    $r=Invoke-RestMethod $b -Method Post -Headers $h -Body $j -TimeoutSec 15
    $sw.Stop()
    $c=$r.choices[0].message.content
    if($c.Length -gt 80){$c=$c.Substring(0,80)}
    Write-Host ("OK  {0}  {1}ms  {2}" -f $m,$sw.ElapsedMilliseconds,$c) -ForegroundColor Green
  }catch{
    $sw.Stop()
    $d=$_.Exception.Message
    if($d.Length -gt 100){$d=$d.Substring(0,100)}
    Write-Host ("ERR {0}  {1}ms  {2}" -f $m,$sw.ElapsedMilliseconds,$d) -ForegroundColor Red
  }
}
Write-Host "SELESAI"
