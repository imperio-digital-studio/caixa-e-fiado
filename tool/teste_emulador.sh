#!/usr/bin/env bash
set -x
PKG=br.com.imperiodigital.caixaefiado
APK=build/app/outputs/flutter-apk/app-release.apk
adb install -r "$APK" || exit 11
adb shell cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.LAUNCHER $PKG | tee launcher.txt
grep -q "$PKG" launcher.txt || exit 12
adb shell monkey -p $PKG -c android.intent.category.LAUNCHER 1
sleep 15
adb shell pidof $PKG | tee pid.txt
test -s pid.txt || exit 13
adb shell dumpsys activity activities > activities.txt
grep -m2 -E "topResumedActivity|mResumedActivity" activities.txt | tee resumed.txt
grep -q "$PKG" resumed.txt || exit 14
adb exec-out screencap -p > tela-inicial-claro.png
adb shell uiautomator dump /sdcard/ui.xml
adb pull /sdcard/ui.xml ui-inicial.xml
grep -oE '(text|content-desc)="[^"]*"' ui-inicial.xml | sort -u | tee textos-inicial.txt
# Traducao pt-BR: nada da base antiga na tela inicial.
if grep -qiE 'Dukaan|Khata|Udhaar|Dashboard|POS Billing|Inventory|Cashbook|Reports|Settings' textos-inicial.txt; then
  echo "TELA INICIAL AINDA COM TEXTO ANTIGO" | tee traducao.txt
  exit 17
fi
# Area de doacao visivel na tela inicial (cartao Apoiar o app).
grep -qi 'Apoiar o app' textos-inicial.txt || { echo "SEM AREA DE DOACAO NA INICIAL" | tee doacao.txt; exit 18; }
grep -qi 'QR Code' textos-inicial.txt || { echo "SEM QR CODE DE DOACAO NA INICIAL" | tee doacao.txt; exit 19; }
grep -q 'Controle de Fiado e Caixa' textos-inicial.txt || { echo "NOME NOVO NAO APARECE NA INICIAL" | tee doacao.txt; exit 20; }
echo "pt-BR e doacao conferidos" | tee traducao.txt
adb logcat -d > logcat.txt
grep -iE "FATAL EXCEPTION" logcat.txt > crash.txt || true
test ! -s crash.txt || exit 15
adb shell cmd uimode night yes
sleep 3
adb shell am force-stop $PKG
adb shell monkey -p $PKG -c android.intent.category.LAUNCHER 1
sleep 12
adb shell pidof $PKG || exit 16
adb exec-out screencap -p > tela-inicial-escuro.png
adb shell uiautomator dump /sdcard/ui.xml
adb pull /sdcard/ui.xml ui-escuro.xml
adb shell cmd uimode night no
echo "TESTE-EMULADOR-OK" | tee resultado.txt
