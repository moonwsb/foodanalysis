import 'package:flutter/material.dart';

class EmptyAnalysisView extends StatelessWidget {
  const EmptyAnalysisView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const _Header(),
        const SizedBox(height: 12),
        const _InfoCard(
          title: 'Analiz türünü seç',
          text: 'Çölyak, diyabet veya ikisini birlikte değerlendirebilirsin.',
        ),
        const _InfoCard(
          title: 'Fotoğrafı yükle',
          text: 'İçindekiler bölümünün fotoğrafını seçip analizi başlat.',
        ),
        const _InfoCard(
          title: 'Sonucu kontrol et',
          text:
              'Bulunan anahtar kelimeler ve model yorumu tek kartta gösterilir.',
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(18, 10, 18, 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF8F3),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFD8D2C6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ürün Etiketi Kontrolü',
            style: TextStyle(
              color: Color(0xFF202521),
              fontSize: 23,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'İçindekiler bölümünü fotoğraftan okuyup çölyak ve diyabet açısından kısa bir değerlendirme oluşturur.',
            style: TextStyle(
              color: Color(0xFF5E6661),
              fontSize: 15,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final String text;

  const _InfoCard({required this.title, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(18, 0, 18, 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF8F3),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFD8D2C6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15.5,
              color: Color(0xFF202521),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            text,
            style: const TextStyle(color: Color(0xFF5E6661), height: 1.35),
          ),
        ],
      ),
    );
  }
}
