# Food Analysis

*Developed in Spring 2026 · Llama explanations added in December 2026*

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
4. **Llama** turns the finding into a short explanation in plain Turkish. This step is optional and cannot change the result.
5. **Flutter** displays the result, explanation, and any detected terms in the [conversation view](app/lib/pages/analysis_page.dart).

### Rules decide, Llama explains

A term such as *dekstroz* or *irmik* means little to a reader who does not know that one is a sugar and the other is made from wheat. Llama explains these terms in a short paragraph. It receives the result and a short note on each detected term, never the text read from the label.

Small language models make mistakes, and Turkish is not among the languages [officially supported by Llama 3.2](https://ollama.com/library/llama3.2). In testing, the model sometimes mixed English words into Turkish sentences or wrongly claimed that an ingredient such as couscous contains no gluten. The API therefore checks every reply. Llama may use only the words it was given and a short list of everyday words, so a reply is dropped if it:

- names another ingredient or a number that is not part of the finding
- contains a foreign word
- contradicts the result, for example by calling the product safe

If a reply is dropped or Ollama is not running, the app shows the rule-based explanation alone. The check compares words, not meaning, so an awkward or inaccurate sentence can still pass. The app labels the text as an AI explanation.

With `llama3.2`, 58 of 60 replies to randomly generated ingredient lists passed the check. Each reply took one to three seconds on a laptop with an RTX 3050 GPU.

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

Open [food_analysis.ipynb](notebooks/food_analysis.ipynb) in Jupyter or Google Colab. Run the dependency and function cells, including the Llama cell, then the FastAPI cells that load the models and define the routes.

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

### 4. Turn on Llama explanations (optional)

The app works without this step and then shows only the rule-based explanation.

Install [Ollama](https://ollama.com/download) on the computer that runs the notebook and download the model, which is about 2 GB. In Google Colab, run the notebook’s Ollama cell instead.

```sh
ollama pull llama3.2
```

The API loads the model when it starts, which can take about a minute the first time.

Set these environment variables before running the Llama cell to change the defaults.

| Variable | Default | Purpose |
| --- | --- | --- |
| `LLAMA_MODEL` | `llama3.2` | Llama model to use. Only `llama3.2` has been tested. |
| `OLLAMA_URL` | `http://127.0.0.1:11434` | Address of the Ollama server |

## Try the API

With the local server running, put a label photo named `label.jpg` in your current directory. The first request checks the server. The second runs both analyses.

```sh
curl http://127.0.0.1:8000/

curl http://127.0.0.1:8000/predict \
  -F "file=@label.jpg" \
  -F "analysis_type=both"
```

Single-mode responses use `sonuc` (result), `aciklama` (explanation), `bulunanlar` (detected terms), and `llama_aciklama` (Llama explanation, or `null` if there is none). Combined responses return `"sonuc": "BOTH"` and group the findings under the `celiac_` and `diabetes_` prefixes.
