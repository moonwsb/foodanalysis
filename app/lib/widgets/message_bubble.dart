import 'package:flutter/material.dart';

import '../models/chat_message.dart';

class MessageBubble extends StatelessWidget {
  final ChatMessage msg;

  const MessageBubble({super.key, required this.msg});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;

    if (msg is UserImageMessage) {
      return _UserImageBubble(message: msg as UserImageMessage);
    }

    if (msg is SystemTextMessage) {
      return _SystemBubble(message: msg as SystemTextMessage);
    }

    if (msg is ResultMessage) {
      final result = msg as ResultMessage;
      final details = _detailsFor(result);

      return Align(
        alignment: Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 18),
          width: screenWidth * 0.86,
          constraints: const BoxConstraints(maxWidth: 520),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFFFAF8F3),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFD8D2C6)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < details.length; i++) ...[
                if (i > 0) ...[
                  const SizedBox(height: 12),
                  const Divider(color: Color(0xFFD8D2C6)),
                  const SizedBox(height: 12),
                ],
                _ResultCard(detail: details[i]),
              ],
            ],
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  List<AnalysisResultDetail> _detailsFor(ResultMessage message) {
    if (message.celiacDetail != null && message.diabetesDetail != null) {
      return [message.celiacDetail!, message.diabetesDetail!];
    }

    return [
      AnalysisResultDetail(
        title: message.analysisType,
        risk: message.overallRisk,
        explanation: _singleExplanation(message),
        detectedTerms: message.detectedTerms ?? const [],
        llamaExplanation: message.llamaExplanation,
      ),
    ];
  }

  String _singleExplanation(ResultMessage message) {
    final terms = message.detectedTerms ?? const [];
    if (terms.isEmpty) return _withOcrPrefix(message.displayText);

    final type = message.analysisType.toLowerCase();
    if (type.contains('çölyak')) {
      return 'Okunan metne göre ürün içeriğinde çölyak açısından riskli olabilecek içerik bulundu.';
    }
    if (type.contains('diyabet')) {
      return 'Okunan metne göre ürün içeriğinde diyabet açısından dikkat edilmesi gereken içerik bulundu.';
    }
    return _withOcrPrefix(message.displayText);
  }
}

class _UserImageBubble extends StatelessWidget {
  final UserImageMessage message;

  const _UserImageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;

    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 18),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: const Color(0xFFDCEBE4),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFB7D0C5)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: Image.memory(
            message.imageBytes,
            width: screenWidth * 0.54,
            height: screenWidth * 0.42,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}

class _SystemBubble extends StatelessWidget {
  final SystemTextMessage message;

  const _SystemBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    if (message.isLoading) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 18),
        child: Row(
          children: [
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message.text,
                style: const TextStyle(
                  color: Color(0xFF3F4743),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 520),
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 18),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF4E5),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFD8D2C6)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.info_outline, color: Color(0xFFB45309), size: 20),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                message.text,
                style: const TextStyle(
                  color: Color(0xFF7C2D12),
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final AnalysisResultDetail detail;

  const _ResultCard({required this.detail});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  detail.title,
                  style: const TextStyle(
                    color: Color(0xFF315B52),
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              _RiskBadge(risk: detail.risk),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _explanationText(),
            style: const TextStyle(
              color: Color(0xFF303632),
              fontSize: 15,
              height: 1.4,
            ),
          ),
          if (detail.detectedTerms.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Text(
              'Tespit edilen riskli içerikler',
              style: TextStyle(
                color: Color(0xFF5E6661),
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: detail.detectedTerms
                  .map(
                    (term) => Chip(
                      label: Text(term, style: const TextStyle(fontSize: 12)),
                      backgroundColor: const Color(0xFFFFF1F2),
                      side: const BorderSide(color: Color(0xFFFECACA)),
                      padding: EdgeInsets.zero,
                    ),
                  )
                  .toList(),
            ),
          ],
          if (detail.llamaExplanation != null) ...[
            const SizedBox(height: 14),
            _LlamaExplanation(text: detail.llamaExplanation!),
          ],
        ],
      ),
    );
  }

  String _explanationText() {
    if (detail.detectedTerms.isEmpty) {
      return _withOcrPrefix(detail.explanation);
    }

    final title = detail.title.toLowerCase();
    if (title.contains('çölyak')) {
      return 'Okunan metne göre ürün içeriğinde çölyak açısından riskli olabilecek içerik bulundu.';
    }
    if (title.contains('diyabet')) {
      return 'Okunan metne göre ürün içeriğinde diyabet açısından dikkat edilmesi gereken içerik bulundu.';
    }

    return _withOcrPrefix(detail.explanation);
  }
}

//llama'nın yazdığı metin, kural tabanlı sonuçla karışmasın diye ayrı ve etiketli bir kutuda gösterilir.
class _LlamaExplanation extends StatelessWidget {
  final String text;

  const _LlamaExplanation({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFE7F3EE),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Yapay zekâ açıklaması',
            style: TextStyle(
              color: Color(0xFF315B52),
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            text,
            style: const TextStyle(
              color: Color(0xFF303632),
              fontSize: 14.5,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

String _withOcrPrefix(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return trimmed;

  final lower = trimmed.toLowerCase();
  if (lower.startsWith('okunan metne göre') ||
      lower.startsWith('görselden') ||
      lower.startsWith('fotoğraf')) {
    return _normalizeBackendText(trimmed);
  }

  return 'Okunan metne göre ${_lowercaseFirst(trimmed)}';
}

String _normalizeBackendText(String text) {
  const prefix = 'Okunan metne göre ';
  if (!text.startsWith(prefix) || text.length <= prefix.length) return text;

  final rest = text.substring(prefix.length);
  return '$prefix${_lowercaseFirst(rest)}';
}

String _lowercaseFirst(String text) {
  if (text.isEmpty) return text;
  return text[0].toLowerCase() + text.substring(1);
}

class _RiskBadge extends StatelessWidget {
  final String risk;

  const _RiskBadge({required this.risk});

  @override
  Widget build(BuildContext context) {
    final color = _badgeColor(risk);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        _displayRisk(risk),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w800,
          fontSize: 12,
        ),
      ),
    );
  }

  Color _badgeColor(String risk) {
    final normalized = risk.toLowerCase();
    if (normalized.contains('risk') ||
        normalized.contains('yuksek') ||
        normalized.contains('yüksek')) {
      return const Color(0xFFB91C1C);
    }
    if (normalized.contains('dusuk') ||
        normalized.contains('düşük') ||
        normalized.contains('guvenli') ||
        normalized.contains('güvenli')) {
      return const Color(0xFF0F766E);
    }
    return const Color(0xFFD97706);
  }

  String _displayRisk(String risk) {
    final normalized = risk.toLowerCase();
    if (normalized == 'düşük' || normalized == 'dusuk') {
      return 'DÜŞÜK RİSK';
    }
    if (normalized == 'yüksek' || normalized == 'yuksek') {
      return 'YÜKSEK RİSK';
    }
    return risk;
  }
}
