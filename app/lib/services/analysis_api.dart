import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../models/chat_message.dart';//backendden geleni resultmassage

class AnalysisApi {
  static const _predictUrl =
      String.fromEnvironment('PREDICT_URL', defaultValue: 'http://localhost:8000/predict');
//endpoint ngork-fastapi
  Future<ResultMessage> analyzeImage({
    required Uint8List imageBytes,
    required AnalysisType analysisType,
  }) async {
    //apiye form-data post isteği
    final request = http.MultipartRequest('POST', Uri.parse(_predictUrl));
    request.fields['analysis_type'] = analysisType.apiValue;
    request.files.add(
      http.MultipartFile.fromBytes('file', imageBytes, filename: 'image.jpg'),
    );

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    if (response.statusCode != 200) {
      throw Exception(
        'API hata döndürdü.\n\n'
        'Status: ${response.statusCode}\n\n'
        'Response body:\n$responseBody',
      );
    }

    if (responseBody.trim().isEmpty) {
      throw Exception('API boş cevap döndürdü.');
    }

    final decoded = jsonDecode(responseBody);
    if (decoded is! Map<String, dynamic>) {
      throw Exception('API JSON object döndürmedi:\n$responseBody');
    }

    return _resultFromJson(decoded, analysisType);
  }

  ResultMessage _resultFromJson(
    Map<String, dynamic> data,
    AnalysisType analysisType,
  ) {
    
    if (data['sonuc'] == 'BOTH') {
      return ResultMessage(
        analysisType: 'Çölyak ve Diyabet',
        overallRisk: 'Ayrı ayrı değerlendirildi',
        displayText: '',
        celiacDetail: AnalysisResultDetail(
          title: 'Çölyak',
          risk: data['celiac_sonuc']?.toString() ?? '-',
          explanation: data['celiac_aciklama']?.toString() ?? '-',
          detectedTerms: _stringList(data['celiac_bulunanlar']),
        ),
        diabetesDetail: AnalysisResultDetail(
          title: 'Diyabet',
          risk: data['diabetes_sonuc']?.toString() ?? '-',
          explanation: data['diabetes_aciklama']?.toString() ?? '-',
          detectedTerms: _stringList(data['diabetes_bulunanlar']),
        ),
      );
    }

    return ResultMessage(
      analysisType: analysisType.displayName,
      overallRisk: data['sonuc']?.toString() ?? 'Sonuç alanı yok',
      displayText: data['aciklama']?.toString() ?? 'Açıklama alanı yok',
      detectedTerms: _stringList(data['bulunanlar']),
    );
  }

  List<String> _stringList(dynamic value) {
    if (value is List) {
      return value.map((item) => item.toString()).toList();
    }
    return const [];
  }
}
