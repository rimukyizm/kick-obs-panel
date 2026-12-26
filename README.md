# Yayın Paneli (OBS)

Kick, Twitch, YouTube ve TikTok canlı yayınları için OBS paneli: **izleyici sayısı**, **takipçi sayısı**
ve **sohbet** tek pencerede. Açılışta platformu seçersin, hesap ya da yayın linkini yapıştırırsın;
panel o platformun kendi tasarımıyla açılır.

<p align="center"><img src="docs/screenshot.png" width="820" alt="Yayın Paneli'nin Kick, Twitch, YouTube ve TikTok görünümleri"></p>

> Ekran görüntüsü demo modundan alınmıştır (`?demo=1`), içindeki kullanıcılar ve mesajlar sahtedir.

## Ne gösterir?

| | Kick | Twitch | YouTube | TikTok |
|---|---|---|---|---|
| İzleyici, yayın süresi, başlık | ✓ | ✓ | ✓ | ✓ |
| Takipçi / abone | ✓ | ✓ | ✓ (YouTube yuvarlayarak verir) | ✓ |
| Canlı sohbet | ✓ | ✓ | ✓ | ✗ |
| Abonelik, hediye, raid, Super Chat vb. | ✓ | ✓ | ✓ | ✗ |
| Yardımcı gerekir mi? | Hayır | Hayır | Evet | Evet |

- **Yalnızca canlı yayınları izler.** Normal video ve klip linklerini kabul etmez. Yayın kapalıysa bekler, başlayınca kendiliğinden açılır.
- **TikTok sohbeti gösterilmez**, çünkü TikTok sohbeti dışarıya açmaz. Bunun yerine izleyici grafiği, toplam izleyen ve yayında gelen takipçiler görünür.
- Ses veya video oynatmaz.

## Kurulum

### 1. İndir

**Code → Download ZIP** ile indir ve bir klasöre çıkar. Dosyalar aynı klasörde kalmalı.

### 2. OBS'e panel olarak ekle

1. `yayin-paneli.html` dosyasını bir tarayıcıya sürükle ve adres çubuğundaki adresi kopyala. Şuna benzer:
   `file:///C:/Users/KULLANICI/Downloads/kick-obs-panel/yayin-paneli.html`
2. OBS'de **Paneller (Docks) → Özel Tarayıcı Panelleri (Custom Browser Docks…)** bölümünü aç.
3. Bir ad yaz, adresi yapıştır ve **Uygula**'ya bas.

### 3. YouTube ve TikTok için yardımcıyı ekle

Kick ve Twitch kullanıyorsan bu adımı atla.

1. OBS'de **Araçlar (Tools) → Betikler (Scripts)** bölümünü aç.
2. **+** düğmesine bas ve `yayin-paneli.lua` dosyasını seç.

Yardımcı bundan sonra OBS ile birlikte açılır ve kapanır. OBS dışında denemek için `yardimci-baslat.bat` dosyasını aç.

## Hangi linkler çalışır?

| Platform | Örnek |
|---|---|
| Kick | `https://kick.com/hesabin` |
| Twitch | `https://www.twitch.tv/hesabin` |
| YouTube | `https://www.youtube.com/@hesabin`, `https://www.youtube.com/watch?v=...`, `https://studio.youtube.com/video/.../livestreaming` |
| TikTok | `https://www.tiktok.com/@hesabin`, `https://www.tiktok.com/@hesabin/live` |

Hesap linki kullanmak daha kullanışlıdır: her yeni yayında link değiştirmen gerekmez.
Linki ya da platformu değiştirmek için paneldeki ayar düğmesine bas.

## URL ayarları

| Parametre | Örnek | Açıklama |
|---|---|---|
| `platform`, `link` | `?platform=twitch&link=https://www.twitch.tv/ahmet` | Seçim ekranını atlar. Aynı anda birden çok platform için her birine ayrı panel eklerken kullan |
| `yazi` | `&yazi=16` | Yazı boyutu, 10-32 arası (varsayılan 14) |
| `seffaf` | `&seffaf=1` | Saydam arka plan (sahneye Tarayıcı Kaynağı olarak eklerken) |
| `demo` | `?demo=1&platform=youtube` | Sahte verilerle önizleme |
| `pusher`, `cluster` | `&pusher=ANAHTAR&cluster=us2` | Kick sohbet anahtarını elle değiştirmek için |

Eski `kick-panel.html?kanal=ahmet` adresi de çalışmaya devam eder.

## Yardımcı ne yapar?

YouTube ve TikTok, bir tarayıcı sayfasının kendilerinden doğrudan veri okumasına izin vermez. `yardimci.ps1`
panelin istediği herkese açık sayfayı indirip panele verir.

- Yalnızca kendi bilgisayarından erişilir (`127.0.0.1:47821`) ve internetteki sitelerden gelen istekleri reddeder.
- Yalnızca YouTube ve TikTok adreslerine gider.
- Hesap, şifre veya oturum kullanmaz, hiçbir şey kaydetmez.

## Sorun giderme

- **"Yardımcı çalışmıyor":** Kurulumun 3. adımını yap. Yaptıysan OBS'in Betikler penceresinde betiği yeniden yükle.
- **"Kick sohbet anahtarını değiştirmiş":** Güncel anahtarı bulursan URL'ye `&pusher=YENI_ANAHTAR&cluster=us2` ekle.
- **"Bu linkte bir hesap bulunamadı":** Linki tarayıcının adres çubuğundan kopyaladığından emin ol.

## Uyarı

Bu proje Kick, Twitch, YouTube veya TikTok ile bağlantılı değildir; adlar ve markalar sahiplerine aittir.
Platformların herkese açık ama belgelenmemiş web uç noktalarını kullanır. Platformlar bunları değiştirirse
panelin güncellenmesi gerekebilir.

## Lisans

[MIT](LICENSE)
