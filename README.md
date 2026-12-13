# Kick OBS Panel

Kick yayınları için OBS paneli: **canlı izleyici sayısı**, **takipçi sayısı** ve **chat** tek pencerede.
Kurulum gerektirmez; tek bir HTML dosyasıdır ve OBS'in kendi tarayıcısında çalışır.

<p align="center"><img src="docs/screenshot.png" width="380" alt="Kick OBS Panel ekran görüntüsü"></p>

> Ekran görüntüsü demo modundan alınmıştır (`?demo=1`), içindeki kullanıcılar ve mesajlar sahtedir.

## Özellikler

- **CANLI / ÇEVRİMDIŞI** durumu, yayın başlığı ve yayın süresi
- **İzleyici sayısı**, yayın boyunca görülen zirve ile birlikte
- **Takipçi sayısı**, panel açıldığından beri gelen yeni takipçilerle birlikte
- **Canlı chat**: rozetler, kullanıcı renkleri, Kick emote'ları, yanıtlar, silinen mesajlar
- **Bildirimler**: abonelik, hediye abonelik, raid, Kicks, ödül kullanımı, yayın başladı/bitti
- Açılışta son 40 mesajı yükler; yukarı kaydırınca otomatik kaydırma durur
- Koyu tema, dar OBS panellerine uygun tasarım, Türkçe arayüz
- Bağlantı koparsa kendiliğinden yeniden bağlanır
- Ses veya video oynatmaz; yalnızca sayıları ve chat yazılarını çeker

## Kurulum

### 1. Dosyayı indir

Bu depoyu indir (**Code → Download ZIP**) ve bir klasöre çıkar, ya da sadece
[`kick-panel.html`](kick-panel.html) dosyasını indir.

### 2. Dosyanın adresini al

`kick-panel.html` dosyasını bir tarayıcıya (Chrome, Edge…) sürükle ve adres çubuğundaki
adresi kopyala. Şuna benzer olur:

```
file:///C:/Users/KULLANICI/Downloads/kick-obs-panel/kick-panel.html
```

Sonuna kendi Kick kullanıcı adını ekle (`kick.com/ahmet` ise `ahmet`):

```
file:///C:/Users/KULLANICI/Downloads/kick-obs-panel/kick-panel.html?kanal=ahmet
```

### 3. OBS'e panel olarak ekle

1. OBS'de üst menüden **Paneller (Docks) → Özel Tarayıcı Panelleri (Custom Browser Docks…)** bölümünü aç.
2. **Panel Adı**: `Kick Panel`, **URL**: 2. adımda hazırladığın adres.
3. **Uygula**'ya bas. Açılan paneli istediğin yere sürükleyip yerleştirebilirsin.

Kanalı sonradan değiştirmek için panelin sağ üstündeki ⚙️ simgesine tıkla.
URL'de `?kanal=` varsa OBS her açılışta o kanalı kullanır; kalıcı değişiklik için
Özel Tarayıcı Panelleri'ndeki URL'yi de güncelle.

### Sahneye koymak istersen (Tarayıcı Kaynağı)

**Kaynaklar → + → Tarayıcı** ekle, URL alanına aynı adresi yapıştır. Saydam arka plan için
sonuna `&seffaf=1` ekle. Genişlik ~400, yükseklik ~800 iyi bir başlangıçtır.

## URL ayarları

| Parametre | Örnek | Açıklama |
|---|---|---|
| `kanal` | `?kanal=ahmet` | Takip edilecek Kick kanalı |
| `yazi` | `&yazi=16` | Yazı boyutu, 10–32 arası (varsayılan 14) |
| `seffaf` | `&seffaf=1` | Saydam arka plan (Tarayıcı Kaynağı için) |
| `demo` | `?demo=1` | Kick'e bağlanmadan sahte verilerle önizleme |
| `pusher`, `cluster` | `&pusher=ANAHTAR&cluster=us2` | Kick chat anahtarını elle değiştirmek için (bkz. Sorun giderme) |

## Nasıl çalışır?

| Veri | Kaynak | Sıklık |
|---|---|---|
| İzleyici, takipçi, yayın durumu | `https://kick.com/api/v2/channels/{kanal}` | 20 saniyede bir |
| Önceki chat mesajları | `https://kick.com/api/v2/channels/{kanal-id}/messages` | Açılışta bir kez |
| Canlı chat ve bildirimler | Kick'in kullandığı Pusher websocket'i (`chatrooms.{id}.v2` vb.) | Anlık |

Kick izleyici ve takipçi sayısını anlık göndermediği için bu sayılar 20 saniyede bir yenilenir.
Hiçbir veri bir sunucuya gönderilmez; panel doğrudan Kick'e bağlanır ve giriş yapmayı gerektirmez.

## Sorun giderme

- **Alt çubukta "Chat anahtarı geçersiz" yazıyor:** Kick chat altyapısının anahtarını değiştirmiş
  olabilir. Güncel anahtarı bulursan URL'ye `&pusher=YENI_ANAHTAR&cluster=us2` ekleyerek kullanabilirsin.
  Ayrıca `kick-panel.html` içindeki `PUSHER_KEY` değerini güncelleyip bir issue/PR açman da iyi olur.
- **"Kick'e ulaşılamadı":** İnternet bağlantını kontrol et; panel kendi kendine tekrar dener.
- **"Kanal bulunamadı":** Kullanıcı adını `kick.com/` sonrasındaki haliyle yazdığından emin ol.

## Uyarı

Bu proje Kick ile resmi bir bağlantıya sahip değildir. Kick'in herkese açık ama belgelenmemiş web
uç noktalarını kullanır; Kick bunları değiştirirse panelin güncellenmesi gerekebilir.

## Lisans

[MIT](LICENSE)
