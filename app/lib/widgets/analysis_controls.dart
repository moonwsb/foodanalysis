import 'package:flutter/material.dart';

import '../models/chat_message.dart';

class AnalysisControls extends StatelessWidget {
  final AnalysisType selectedType;
  final bool isAnalyzing;
  final ValueChanged<AnalysisType> onTypeChanged;
  final VoidCallback onCameraTap;
  final VoidCallback onGalleryTap;

  const AnalysisControls({
    super.key,
    required this.selectedType,
    required this.isAnalyzing,
    required this.onTypeChanged,
    required this.onCameraTap,
    required this.onGalleryTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFD8D2C6))),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Analiz edilecek hastalık',
                style: TextStyle(
                  color: Color(0xFF315B52),
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                _typeChip(AnalysisType.celiac, 'Çölyak'),
                _typeChip(AnalysisType.diabetes, 'Diyabet'),
                _typeChip(AnalysisType.both, 'Çölyak ve Diyabet'),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: isAnalyzing ? null : onCameraTap,
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: const Text('Kamera'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: isAnalyzing ? null : onGalleryTap,
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Galeri'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _typeChip(AnalysisType type, String label) {
    final selected = selectedType == type;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: isAnalyzing ? null : (_) => onTypeChanged(type),
      showCheckmark: false,
      selectedColor: const Color(0xFF315B52),
      backgroundColor: const Color(0xFFF4F1EA),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      labelStyle: TextStyle(
        color: selected ? Colors.white : const Color(0xFF303632),
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
