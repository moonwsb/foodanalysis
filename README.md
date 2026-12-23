# Food Analysis

Flutter uygulaması, gıda etiketi fotoğrafını FastAPI sunucusuna gönderir. Sunucu EasyOCR ile metni okuyup gluten ve şekerle ilgili bulguları döndürür. OCR hataları sonuçları etkileyebilir.

## Sunucu

[Notebook](notebooks/food_analysis.ipynb) içindeki API hücreleri çalışma dizininde `colyak_model.pkl` ve `diyabet_model.pkl` dosyalarını bekler. Bu dosyalar depoya dahil değildir. Gluten modelini eğitmek için `balanced_gluten_dataset.csv` ile `train_model()` kullanılabilir. ngrok kullanıyorsanız `NGROK_AUTHTOKEN` ortam değişkenini ayarlayın ve sunucunun verdiği adresi kullanın.

## Flutter uygulaması

Dart 3.10.3 veya uyumlu bir 3.x sürümünü içeren Flutter SDK ile depo kökünden çalıştırın. Örnek adresi cihazdan erişilebilen kendi sunucunuzla değiştirin.

```sh
cd app
flutter pub get
flutter run --dart-define=PREDICT_URL=https://example.com/predict
```

Adres belirtilmezse uygulama `http://localhost:8000/predict` kullanır. Fiziksel telefonda localhost telefonun kendisini gösterir.
