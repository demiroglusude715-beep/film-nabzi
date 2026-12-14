# Film Nabzı 🎬

**İngilizce ve Türkçe film yorumları için cihaz üstü (internetsiz) duygu analizi uygulaması.**

Derin Öğrenme dersi final projesi · Sude Demiroğlu · Atatürk Üniversitesi, Veri Bilimi ve Analitiği

Model Google Colab'da eğitildi: Embedding + GRU, IMDB + Rotten Tomatoes + iki Türkçe Beyazperde veri seti. Sonra TensorFlow Lite'a çevrildi (2,1 MB). Uygulama modeli telefonun içinde çalıştırır; yazılan yorumlar hiçbir yere gönderilmez, uygulamanın internet izni yoktur.

## Ekranlar

| Ekran | Ne yapıyor |
|---|---|
| **Analiz** | Yorumu yazınca dil otomatik algılanır (🇹🇷/🇬🇧). Animasyonlu gösterge olumlu/olumsuz kararı ve güven yüzdesini gösterir. **Kararı etkileyen kelimeler** mavi/kırmızı renklenir; her kelime tek tek çıkarılıp olasılığın nasıl değiştiğine bakılarak hesaplanır (occlusion). |
| **Geçmiş** | Yapılan analizler telefonda saklanır. Olumlu/olumsuz oranı gösterilir. Sola kaydırarak silinir, dokununca yeniden açılır. |
| **Model** | Test başarıları, son yorumun her adımda nasıl dönüştüğü ("Nasıl çalışıyor?"), veri kaynakları, tema seçimi. |
| **Model doğrulama** | Colab'da kaydedilen test cümlelerini telefonda işleyip ön işlemenin ve modelin Python'la **birebir aynı** sonucu verdiğini kontrol eder. |

## Ön işleme hattı (Python ile birebir aynı)

`dil tespiti → NFC → HTML/link temizliği → dile göre küçük harf (Türkçe I/İ düzeltmesi) → uzatma kısaltma → izinsiz karakter temizliği → ASCII sadeleştirme → WordPiece → başa 0 ile 256'ya tamamlama → TFLite modeli`

- `lib/core/preprocess.dart`: notebook'taki `dil_tespit`, `normalize_et`, `ascii_katla`
- `lib/core/wordpiece.dart`: notebook'taki `sade_wordpiece`
- `test/preprocess_test.dart`: `esleme_testleri.json` içindeki her cümlede bütün ara adımları Python çıktısıyla karşılaştırır

## Klasör yapısı

```
assets/          model.tflite, vocab.txt, config.json, esleme_testleri.json (Colab'dan)
lib/core/        ön işleme, WordPiece, TFLite modeli, analiz hattı, geçmiş
lib/screens/     açılış, analiz, geçmiş, model, doğrulama ekranları
lib/widgets/     gösterge, kelime renklendirme, logo
test/            Python ile birebir aynılık testleri
tool/            Android ayar betiği
branding/        uygulama ikonu
.github/workflows/build-apk.yml   GitHub'da APK'yı otomatik derler
```

## APK nasıl alınır

1. `assets/` klasörüne Colab'dan inen `uygulama_paketi.zip` içindeki dosyaları koy.
2. Projeyi GitHub'a yükle. **Actions** sekmesinde "APK derle" işi kendiliğinden çalışır (yaklaşık 8–12 dakika).
3. İş yeşil ✓ olunca içine gir, en alttaki **Artifacts** bölümünden `app-release-apk` dosyasını indir.
4. Zip'in içindeki `app-release.apk` dosyasını telefona at ve kur. "Bilinmeyen kaynaklardan yükleme" izni istenirse ver.
