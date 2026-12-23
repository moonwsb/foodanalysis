import 'package:flutter/material.dart';

class InfoPage extends StatelessWidget {
  const InfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2EFE8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF2EFE8),
        title: const Text(
          'Uygulama Bilgisi',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
        children: const [
          _InfoHero(),
          SizedBox(height: 18),
          _InfoSection(
            title: 'Nasıl çalışır?',
            color: Color(0xFFFFF3D8),
            text:
                'Diyabet veya çölyak açısından incelemek istediğiniz paketli gıdanın içindekiler kısmının fotoğrafını yükleyin. Uygulama fotoğraftaki yazıları okuyup seçtiğiniz hastalık türüne göre değerlendirir. Belirgin riskli içerikler tespit edilirse sonucu ve bulunan ifadeleri size gösterir.',
          ),
          _InfoSection(
            title: 'Çölyak',
            color: Color(0xFFE7F3EE),
            text:
                'Çölyak, gluten içeren besinlere karşı gelişen hassasiyetle ilişkili bir durumdur. Bu uygulama etikette gluten, buğday, arpa, çavdar gibi riskli ifadeleri arar ve model sonucuyla birlikte yorumlar.',
          ),
          _InfoSection(
            title: 'Diyabet',
            color: Color(0xFFEAF0FF),
            text:
                'Diyabet analizinde şeker, glikoz, fruktoz, şurup ve benzeri ifadeler kontrol edilir. Amaç, etiket metnindeki belirgin şeker kaynaklarını hızlıca fark etmeye yardımcı olmaktır.',
          ),
          _InfoSection(
            title: 'Önemli not',
            color: Color(0xFFFFE8E3),
            text:
                'Bu uygulama tıbbi tanı koymaz. Sonuçlar ürün etiketindeki bilgiler üzerinden ön değerlendirme sunar; sağlık kararları için doktor veya diyetisyen görüşü alınmalıdır.',
          ),
        ],
      ),
    );
  }
}

class _InfoHero extends StatelessWidget {
  const _InfoHero();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F0FA),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFC7D6EA)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bu uygulama ne yapar?',
            style: TextStyle(
              color: Color(0xFF28496B),
              fontSize: 23,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Paketli gıdanın içindekiler bölümünü okuyarak seçilen hastalık için dikkat edilmesi gereken ifadeleri gösterir. Sonuçlar, kullanıcıya etiketi daha hızlı yorumlama konusunda yardımcı olmak için hazırlanır.',
            style: TextStyle(
              color: Color(0xFF46586B),
              fontSize: 15,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  final String title;
  final String text;
  final Color color;

  const _InfoSection({
    required this.title,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0x14000000)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: Color(0xFF202521),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            text,
            style: const TextStyle(
              fontSize: 14.5,
              height: 1.45,
              color: Color(0xFF5E6661),
            ),
          ),
        ],
      ),
    );
  }
}
