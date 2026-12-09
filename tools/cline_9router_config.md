# Konfigurasi Cline + 9Router

## Status: ✅ Sudah Diperbaiki

### 1. File yang diubah
```
C:\Users\MyBook SAGA 10\.cline\data\settings\models.json
```

### 2. Perubahan
Provider `g` (9Router) sekarang memiliki:
- **apiKey**: `sk-246968e9f2b20286-tgm7ya-31820d8e` (dari `9router_key.txt`)
- **defaultModelId**: `cf/@cf/openai/gpt-oss-120b`

### 3. Backup
Backup asli disimpan di:
```
C:\Users\MyBook SAGA 10\.cline\data\settings\models.json.bak
```

### 4. Model yang Sudah Dites dan Bisa Dipakai

| Model | Kecepatan | Cocok untuk |
|---|---|---|
| `cf/@cf/openai/gpt-oss-120b` | ~1-4 detik | Coding Godot, reasoning, arsitektur |
| `cf/@cf/openai/gpt-oss-20b` | ~1 detik | Task ringan, fast response |
| `cf/@cf/qwen/qwen2.5-coder-32b-instruct` | ~1 detik | Coding spesifik |
| `cf/@cf/meta/llama-3.3-70b-instruct-fp8-fast` | ~1 detik | Arsitektur, logika AI |
| `openrouter/nvidia/nemotron-3.5-lightning:free` | ~1 detik | Gratis, pengujian |
| `agnes/agnes-3.0-flash` | ~0.4 detik | Task sangat cepat |
| `cx/gpt-reserve` | ~0.8 detik | Fallback kuat |
| `openrouter/openrouter/free` | ~5 detik | Gratis, auto-pilih |

### 5. Cara Reset Percakapan Cline

Untuk menghilangkan error `content: array/null`, lakukan:

1. **Buat percakapan baru** di Cline (bukan lanjut dari percakapan lama)
2. Jika masih error, hapus riwayat sesi:
   ```
   C:\Users\MyBook SAGA 10\.cline\data\db\sessions.db
   ```
   (Backup dulu sebelum hapus)

### 6. Payload yang Benar untuk 9Router

```json
{
  "model": "cf/@cf/openai/gpt-oss-120b",
  "messages": [
    {
      "role": "user",
      "content": "Jelaskan cara memperbaiki ai_controller.gd"
    }
  ],
  "stream": false
}
```

**JANGAN** gunakan:
```json
"content": [
  {
    "type": "text",
    "text": "..."
  }
]
```

atau:
```json
"content": null
```

### 7. Testing Koneksi

```powershell
# Test langsung
$k = Get-Content 'C:\Users\MyBook SAGA 10\.cline\9router_key.txt'
$b = 'http://localhost:20128/v1/chat/completions'
$h = @{ Authorization = "Bearer $k"; 'Content-Type' = 'application/json' }
$body = @{
  model = 'cf/@cf/openai/gpt-oss-120b'
  messages = @(@{ role = 'user'; content = 'Tes. Jawab: OK.' })
  stream = $false
} | ConvertTo-Json
Invoke-RestMethod $b -Method Post -Headers $h -Body $body
```

Hasil yang diharapkan:
```text
OK
```

### 8. Rekomendasi Model per Task

| Task | Model yang Disarankan |
|---|---|
| Coding Godot/GDScript | `cf/@cf/qwen/qwen2.5-coder-32b-instruct` |
| Task cepat (rename, syntax) | `agnes/agnes-3.0-flash` |
| Task berat (AI boss, desain) | `cf/@cf/meta/llama-3.3-70b-instruct-fp8-fast` |
| Task gratis / pengujian | `openrouter/nvidia/nemotron-3.5-lightning:free` |
| Default semua task | `cf/@cf/openai/gpt-oss-120b` |
