import 'dart:typed_data';

enum AnalysisType { diabetes, celiac, both }

extension AnalysisTypeExt on AnalysisType {
  String get displayName {
    switch (this) {
      case AnalysisType.diabetes:
        return 'Diyabet';
      case AnalysisType.celiac:
        return 'Çölyak';
      case AnalysisType.both:
        return 'Çölyak ve Diyabet';
    }
  }

  String get apiValue {
    switch (this) {
      case AnalysisType.diabetes:
        return 'diabetes';
      case AnalysisType.celiac:
        return 'celiac';
      case AnalysisType.both:
        return 'both';
    }
  }
}

// Sohbet ekranında fotoğraf, yükleme mesajı ve analiz sonucu aynı listede tutulur.
abstract class ChatMessage {}

class UserImageMessage extends ChatMessage {
  final Uint8List imageBytes;
  UserImageMessage(this.imageBytes);
}

class SystemTextMessage extends ChatMessage {
  final String text;
  final bool isLoading;
  SystemTextMessage(this.text, {this.isLoading = false});
}

class ResultMessage extends ChatMessage {
  final String analysisType;
  final String overallRisk;
  final String displayText;
  final List<String>? detectedTerms;
  final String? llamaExplanation;
  final AnalysisResultDetail? celiacDetail;
  final AnalysisResultDetail? diabetesDetail;

  ResultMessage({
    required this.analysisType,
    required this.overallRisk,
    required this.displayText,
    this.detectedTerms,
    this.llamaExplanation,
    this.celiacDetail,
    this.diabetesDetail,
  });
}

class AnalysisResultDetail {
  final String title;
  final String risk;
  final String explanation;
  final List<String> detectedTerms;
  final String? llamaExplanation;

  AnalysisResultDetail({
    required this.title,
    required this.risk,
    required this.explanation,
    required this.detectedTerms,
    this.llamaExplanation,
  });
}
