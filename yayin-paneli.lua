-- Yayın Paneli: YouTube ve TikTok yardımcısını OBS ile birlikte açıp kapatır.
-- OBS > Araçlar > Betikler > + ile bu dosyayı ekle. Kick ve Twitch için gerekmez.
obs = obslua
local ffi = require("ffi")

ffi.cdef [[
  typedef struct {
    uint32_t cb; wchar_t *a, *b, *c;
    uint32_t x, y, w, h, cx, cy, fill, flags;
    uint16_t show, r2; uint8_t *r3; void *hin, *hout, *herr;
  } YP_STARTUPINFOW;
  typedef struct { void *process, *thread; uint32_t pid, tid; } YP_PROCINFO;
  int MultiByteToWideChar(uint32_t cp, uint32_t fl, const char *s, int n, wchar_t *w, int wn);
  int CreateProcessW(const wchar_t *app, wchar_t *cmd, void *pa, void *ta, int inherit,
    uint32_t flags, void *env, const wchar_t *dir, YP_STARTUPINFOW *si, YP_PROCINFO *pi);
  int TerminateProcess(void *h, uint32_t code);
  int CloseHandle(void *h);
  uint32_t GetCurrentProcessId();
]]

local CREATE_NO_WINDOW = 0x08000000
local CP_UTF8 = 65001
local surec = nil

local function genis(s)
  local n = ffi.C.MultiByteToWideChar(CP_UTF8, 0, s, -1, nil, 0)
  local w = ffi.new("wchar_t[?]", n)
  ffi.C.MultiByteToWideChar(CP_UTF8, 0, s, -1, w, n)
  return w
end

function script_description()
  return "Yayın Paneli'nin YouTube ve TikTok yardımcısı. OBS açıkken arka planda çalışır, OBS kapanınca kapanır."
end

function script_load(settings)
  if surec ~= nil then return end
  local betik = script_path() .. "yardimci.ps1"
  local komut = 'powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "' .. betik
    .. '" -EbeveynPid ' .. tostring(ffi.C.GetCurrentProcessId())
  local si = ffi.new("YP_STARTUPINFOW")
  si.cb = ffi.sizeof(si)
  local pi = ffi.new("YP_PROCINFO")
  if ffi.C.CreateProcessW(nil, genis(komut), nil, nil, 0, CREATE_NO_WINDOW, nil, nil, si, pi) == 0 then
    obs.script_log(obs.LOG_WARNING, "Yardımcı başlatılamadı: " .. betik)
    return
  end
  ffi.C.CloseHandle(pi.thread)
  surec = pi.process
  obs.script_log(obs.LOG_INFO, "Yardımcı başlatıldı")
end

function script_unload()
  if surec ~= nil then
    ffi.C.TerminateProcess(surec, 0)
    ffi.C.CloseHandle(surec)
    surec = nil
  end
end
