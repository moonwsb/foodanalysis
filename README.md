# Food Analysis

*Developed in Spring 2026*

Food Analysis is a Flutter app that helps people who avoid gluten or monitor their sugar intake read packaged food labels. Take a photo or choose one from your gallery to check for gluten sources, sugar content, or both.

[Flutter app](app/) · [Python notebook](notebooks/food_analysis.ipynb) · [Setup](#getting-started) · [API example](#try-the-api)

## About the project

A single package can spread important information across three places. The front may carry a “gluten-free” claim, the ingredient list names what went into the product, and the nutrition table gives the amount of sugar. I built Food Analysis to help readers compare these details and see which words or numbers led to each finding.

The app sends the photo to a Python API, where EasyOCR reads **Turkish and English** text. The API combines machine learning with rules for interpreting ingredient names, label claims, and sugar quantities. The app then shows the findings in **Turkish** alongside the original photo, so readers can check the explanation against the package.

## What the scanner checks

| Mode | What it looks for | API value |
| --- | --- | --- |
| Gluten | Gluten-free claims and ingredients such as wheat, barley, or rye | `celiac` |
| Sugar | Sugar amounts, sugar-free claims, and names of sugar sources | `diabetes` |
| Combined | Separate gluten and sugar findings from the same photo | `both` |

### Why the wording matters

A simple keyword search can flag the word *gluten* in *gluten-free*. Food Analysis checks the full phrase against the ingredient list. If a label says **“glutensiz”** but the scanner also reads **“buğday unu”** (wheat flour), the app flags the conflict and asks the reader to check the package.

For sugar, the scanner gives priority to a numeric amount when it can read one. Otherwise, it uses label claims, ingredient matches, and the model prediction.

> [!NOTE]
> OCR can miss ingredients or misread quantities. Check the original label before making dietary decisions. The scanner cannot verify cross-contact or predict a person’s blood glucose response.

## How it works

1. **Flutter** sends the photo and selected mode to FastAPI through the [API client](app/lib/services/analysis_api.dart) as a multipart request.
2. **EasyOCR** extracts Turkish and English text from the image on the server.
3. **Python** combines label rules with model predictions. The gluten classifier uses TF-IDF features and logistic regression.
4. **Flutter** displays the result, explanation, and any detected terms in the [conversation view](app/lib/pages/analysis_page.dart).

## Getting started

> [!IMPORTANT]
> The repository includes the app and the API notebook. **Model files and training data are not included.** The API loads both models at startup, even when you select a single analysis mode.

### 1. Prepare the models

Place the files in the notebook’s working directory.

| File | Purpose |
| --- | --- |
| `colyak_model.pkl` | Gluten classifier. Supply a trained model or run `train_model()` after the notebook defines it. |
| `balanced_gluten_dataset.csv` | Needed only to train the gluten classifier. The notebook expects `ingredients` and `contains_gluten` columns. |
| `diyabet_model.pkl` | Sugar classifier. Supply a compatible trained model separately. The notebook does not train this model. |

### 2. Start the API

Open [food_analysis.ipynb](notebooks/food_analysis.ipynb) in Jupyter or Google Colab. Run the dependency and function cells, then the FastAPI cells that load the models and define the routes.

For a local server, run this in a new cell after the routes are defined. Skip the final two ngrok cells.

```python
from threading import Thread
import uvicorn

Thread(
    target=uvicorn.run,
    args=(app,),
    kwargs={"host": "127.0.0.1", "port": 8000},
    daemon=True,
).start()
```

For a physical phone or a Colab runtime, set `NGROK_AUTHTOKEN` in the notebook environment and run the final two ngrok cells instead. Copy the public HTTPS address and append `/predict`. Keep the notebook running while using the app.

### 3. Run the Flutter app

Use a Flutter SDK with Dart `^3.10.3`. From the repository root, run the following commands for a client on the same machine as the API.

```sh
cd app
flutter pub get
flutter run
```

The default endpoint is `http://localhost:8000/predict`. On a phone, `localhost` points to the phone itself. Replace the example URL below with the full endpoint from step 2.

```sh
flutter run --dart-define=PREDICT_URL=https://your-host.example/predict
```

## Try the API

With the local server running, put a label photo named `label.jpg` in your current directory. The first request checks the server. The second runs both analyses.

```sh
curl http://127.0.0.1:8000/

curl http://127.0.0.1:8000/predict \
  -F "file=@label.jpg" \
  -F "analysis_type=both"
```

Single-mode responses use `sonuc` (result), `aciklama` (explanation), and `bulunanlar` (detected terms). Combined responses return `"sonuc": "BOTH"` and group the findings under the `celiac_` and `diabetes_` prefixes.
