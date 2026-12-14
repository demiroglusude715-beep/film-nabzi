#!/usr/bin/env bash
# Android klasörünü Flutter'ın resmi şablonundan oluşturur, sonra
# uygulama adını, minimum Android sürümünü ve ikonu ayarlar.
set -euo pipefail

if [ ! -d android ]; then
  flutter create --platforms=android --org com.sudedemiroglu --project-name film_nabzi .
fi
# flutter create varsayılan sayaç testini ekliyor, bu projede yok
rm -f test/widget_test.dart

GRADLE=android/app/build.gradle.kts
if [ -f "$GRADLE" ]; then
  sed -i 's/minSdk = flutter.minSdkVersion/minSdk = 26/' "$GRADLE"
  grep -q "minSdk = 26" "$GRADLE" || { echo "::error::minSdk ayarlanamadı"; cat "$GRADLE"; exit 1; }
else
  GRADLE=android/app/build.gradle
  sed -i 's/minSdkVersion flutter.minSdkVersion/minSdkVersion 26/; s/minSdk = flutter.minSdkVersion/minSdk = 26/' "$GRADLE"
fi

MANIFEST=android/app/src/main/AndroidManifest.xml
sed -i 's/android:label="[^"]*"/android:label="Film Nabzı"/' "$MANIFEST"

for d in mdpi hdpi xhdpi xxhdpi xxxhdpi; do
  cp "branding/android/mipmap-$d/ic_launcher.png" "android/app/src/main/res/mipmap-$d/ic_launcher.png"
done

# tflite_flutter eklentisi Java 11, Kotlin 17 hedefliyor; bu uyumsuzluk derlemeyi durdurmasın
printf '\nkotlin.jvm.target.validation.mode=warning\n' >> android/gradle.properties

echo "Android ayarları tamam:"
grep -n "minSdk" "$GRADLE"
grep -n "android:label" "$MANIFEST"
