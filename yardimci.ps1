# Yayin Paneli - yerel yardimci
#
# YouTube ve TikTok, tarayicidaki bir sayfanin kendilerinden dogrudan veri okumasina izin vermez.
# Bu betik yalnizca bu bilgisayarda (127.0.0.1) dinler, panelin istedigi herkese acik sayfayi
# indirir ve panele geri verir. Sadece asagidaki YouTube/TikTok adreslerine gider; hesap, cerez
# veya sifre kullanmaz, hicbir sey kaydetmez.
#
# Elle calistirmak icin: yardimci-baslat.bat
param(
  [int]$Port = 47821,
  [int]$EbeveynPid = 0   # verilirse, o program (OBS) kapaninca yardimci da kapanir
)
$ErrorActionPreference = 'Stop'

$kod = @'
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Net;
using System.Net.Http;
using System.Text;
using System.Threading;
using System.Threading.Tasks;

public static class YayinYardimcisi {
  const string Surum = "1";
  const int EnFazlaGovde = 256 * 1024;
  const string UA = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36";
  static readonly HashSet<string> Izinli = new HashSet<string>(StringComparer.OrdinalIgnoreCase) {
    "www.youtube.com", "youtube.com", "m.youtube.com", "youtu.be",
    "www.tiktok.com", "tiktok.com", "m.tiktok.com", "vm.tiktok.com", "vt.tiktok.com", "webcast.tiktok.com"
  };
  static HttpClient istemci;

  public static void Calistir(int port, int ebeveynPid) {
    ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;
    ServicePointManager.DefaultConnectionLimit = 16;
    var h = new HttpClientHandler();
    h.AllowAutoRedirect = false;
    h.UseCookies = false;
    h.AutomaticDecompression = DecompressionMethods.GZip | DecompressionMethods.Deflate;
    istemci = new HttpClient(h);
    istemci.Timeout = TimeSpan.FromSeconds(20);

    if (ebeveynPid > 0) {
      Process p;
      try { p = Process.GetProcessById(ebeveynPid); } catch (ArgumentException) { return; }
      var t = new Thread(delegate() { p.WaitForExit(); Environment.Exit(0); });
      t.IsBackground = true;
      t.Start();
    }

    var dinleyici = new HttpListener();
    dinleyici.Prefixes.Add("http://127.0.0.1:" + port + "/");
    dinleyici.Start();
    while (true) {
      var ctx = dinleyici.GetContext();
      Task.Run(() => Isle(ctx));
    }
  }

  static bool AdresUygun(Uri u) {
    return u.Scheme == "https" && u.IsDefaultPort && u.UserInfo == "" && Izinli.Contains(u.Host);
  }

  static async Task Isle(HttpListenerContext ctx) {
    var istek = ctx.Request;
    var yanit = ctx.Response;
    try {
      // Yalnizca diskten acilan panel (Origin: null) kabul edilir; internetteki siteler kullanamaz.
      if (istek.Headers["Origin"] != "null" || istek.Headers["Host"] != "127.0.0.1:" + istek.LocalEndPoint.Port) { Yaz(yanit, 403, "yalnizca panel kullanabilir"); return; }
      yanit.Headers["Access-Control-Allow-Origin"] = "null";
      yanit.Headers["Access-Control-Expose-Headers"] = "X-Son-Adres";
      yanit.Headers["Cache-Control"] = "no-store";
      if (istek.HttpMethod == "OPTIONS") {
        yanit.Headers["Access-Control-Allow-Methods"] = "GET, POST";
        yanit.Headers["Access-Control-Allow-Headers"] = "Content-Type";
        yanit.Headers["Access-Control-Allow-Private-Network"] = "true";
        Yaz(yanit, 204, null);
        return;
      }
      if (istek.Url.AbsolutePath == "/durum") { Yaz(yanit, 200, "yayin-paneli-yardimci " + Surum); return; }
      if (istek.Url.AbsolutePath != "/al") { Yaz(yanit, 404, "bilinmeyen istek"); return; }

      Uri hedef;
      if (!Uri.TryCreate(istek.QueryString["u"], UriKind.Absolute, out hedef) || !AdresUygun(hedef)) {
        Yaz(yanit, 400, "bu adrese izin yok"); return;
      }
      byte[] govde = null;
      if (istek.HttpMethod == "POST") {
        if (hedef.Host != "www.youtube.com" || !hedef.AbsolutePath.StartsWith("/youtubei/v1/")) { Yaz(yanit, 400, "bu adrese izin yok"); return; }
        govde = await Oku(istek.InputStream, EnFazlaGovde);
      } else if (istek.HttpMethod != "GET") { Yaz(yanit, 405, "desteklenmiyor"); return; }

      for (int adim = 0; adim < 6; adim++) {
        var m = new HttpRequestMessage(govde != null ? HttpMethod.Post : HttpMethod.Get, hedef);
        m.Headers.TryAddWithoutValidation("User-Agent", UA);
        m.Headers.TryAddWithoutValidation("Accept-Language", "tr-TR,tr;q=0.9,en;q=0.6");
        // YouTube'un cerez penceresine "tumunu reddet" yaniti
        if (hedef.Host.EndsWith("youtube.com")) m.Headers.TryAddWithoutValidation("Cookie", "SOCS=CAI");
        if (hedef.Host.EndsWith("tiktok.com")) m.Headers.TryAddWithoutValidation("Referer", "https://www.tiktok.com/");
        if (govde != null) {
          m.Content = new ByteArrayContent(govde);
          m.Content.Headers.TryAddWithoutValidation("Content-Type", "application/json");
        }
        using (var r = await istemci.SendAsync(m)) {
          int kod = (int)r.StatusCode;
          if (kod >= 300 && kod < 400 && r.Headers.Location != null) {
            var sonraki = new Uri(hedef, r.Headers.Location);
            if (!AdresUygun(sonraki)) { Yaz(yanit, 502, "izin verilmeyen adrese yonlendirme"); return; }
            hedef = sonraki;
            continue;
          }
          var veri = await r.Content.ReadAsByteArrayAsync();
          yanit.StatusCode = kod;
          yanit.ContentType = "text/plain; charset=utf-8";
          yanit.Headers["X-Content-Type-Options"] = "nosniff";
          yanit.Headers["X-Son-Adres"] = hedef.AbsoluteUri;
          yanit.ContentLength64 = veri.Length;
          await yanit.OutputStream.WriteAsync(veri, 0, veri.Length);
          yanit.Close();
          return;
        }
      }
      Yaz(yanit, 502, "cok fazla yonlendirme");
    } catch (Exception e) {
      try { Yaz(yanit, 502, "hedefe ulasilamadi: " + e.GetBaseException().Message); } catch { try { yanit.Abort(); } catch { } }
    }
  }

  static async Task<byte[]> Oku(Stream s, int sinir) {
    var ms = new MemoryStream();
    var tampon = new byte[8192];
    int n;
    while ((n = await s.ReadAsync(tampon, 0, tampon.Length)) > 0) {
      if (ms.Length + n > sinir) throw new InvalidOperationException("istek cok buyuk");
      ms.Write(tampon, 0, n);
    }
    return ms.ToArray();
  }

  static void Yaz(HttpListenerResponse yanit, int kod, string metin) {
    yanit.StatusCode = kod;
    if (metin != null) {
      var b = Encoding.UTF8.GetBytes(metin);
      yanit.ContentType = "text/plain; charset=utf-8";
      yanit.ContentLength64 = b.Length;
      yanit.OutputStream.Write(b, 0, b.Length);
    }
    yanit.Close();
  }
}
'@
Add-Type -TypeDefinition $kod -ReferencedAssemblies System.Net.Http

try {
  Write-Host "Yayin Paneli yardimcisi calisiyor (127.0.0.1:$Port). Bu pencere acik kaldikca YouTube ve TikTok calisir."
  [YayinYardimcisi]::Calistir($Port, $EbeveynPid)
} catch [System.Net.HttpListenerException] {
  # Baglanti noktasi kullaniliyor: buyuk olasilikla yardimci zaten acik
  Write-Host "Yardimci baslatilamadi, zaten calisiyor olabilir: $($_.Exception.Message)"
  exit 1
}
