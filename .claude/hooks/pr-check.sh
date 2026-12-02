#!/usr/bin/env bash
# PR açılmadan önce PR notunu ve dürüst öz puanı zorunlu kılar. Kurallar: CLAUDE.md › PR notu ve dürüst puan
# Girdi: Claude Code PreToolUse JSON (stdin). Çıkış 2 = PR açma engellenir, stderr ajana gösterilir.
in=$(cat)

# Yalnız PR oluşturma çağrıları: Bash'te `gh pr create` ya da GitHub MCP create_pull_request
if ! printf '%s' "$in" | grep -Eq 'gh pr create|create_pull_request'; then exit 0; fi

text="$in"
# --body-file / -F ile verilen dosyayı da oku
bf=$(printf '%s' "$in" | grep -oE '(--body-file|-F)[ =]+[^ "\]+' | head -1 | sed -E 's/^(--body-file|-F)[ =]+//')
if [ -n "$bf" ] && [ -f "$bf" ]; then text="$text
$(cat "$bf")"; fi

err=""
printf '%s' "$text" | grep -q '## Nas'               || err="$err\n- '## Nasıl denendi' bölümü yok (çalıştırdığın komutlar + sonuçları)."
printf '%s' "$text" | grep -q '## Bilinen eksikler'  || err="$err\n- '## Bilinen eksikler' bölümü yok (yoksa 'bilinen yok' yaz)."

score=$(printf '%s' "$text" | grep -oE 'PUAN: *[0-9]{1,2}/10' | head -1 | grep -oE '[0-9]{1,2}' | head -1)
kontrol=$(printf '%s' "$text" | grep -oE 'KONTROL: *(hafif|normal|derin)' | head -1 | sed -E 's/KONTROL: *//')

if [ -z "$score" ]; then
  err="$err\n- 'PUAN: N/10' satırı yok. CLAUDE.md'deki kesinti tablosuna göre DÜRÜST puan ver."
elif [ "$score" -gt 10 ]; then
  err="$err\n- PUAN 0–10 arasında olmalı."
else
  if   [ "$score" -ge 9 ]; then want=hafif
  elif [ "$score" -ge 7 ]; then want=normal
  else want=derin; fi
  [ "$kontrol" = "$want" ] || err="$err\n- PUAN $score için satır tam olarak 'KONTROL: $want' olmalı (şu an: '${kontrol:-yok}')."
  if [ "$score" -le 4 ] && ! printf '%s' "$in" | grep -Eq -- '--draft|"draft" *: *true'; then
    err="$err\n- PUAN $score ≤ 4: PR taslak (draft) açılmalı (gh pr create --draft)."
  fi
fi

if [ -n "$err" ]; then
  printf 'PR açılmadı — PR notu eksik:%b\nŞablon: .github/pull_request_template.md · Kurallar: CLAUDE.md › PR notu ve dürüst puan\n' "$err" >&2
  exit 2
fi
exit 0
