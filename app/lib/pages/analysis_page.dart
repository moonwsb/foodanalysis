import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/chat_message.dart';
import '../services/analysis_api.dart';
import '../widgets/analysis_controls.dart';
import '../widgets/empty_analysis_view.dart';
import '../widgets/message_bubble.dart';
import 'info_page.dart';

//analiz türünü seçiyor, kamera veya galeriden fotoğraf seçiyor, ardından fotoğraf API’ye
class AnalysisPage extends StatefulWidget {
  const AnalysisPage({super.key});

  @override
  State<AnalysisPage> createState() => _AnalysisPageState();
}

class _AnalysisPageState extends State<AnalysisPage> {
  final _api = AnalysisApi();
  final _picker = ImagePicker();

  final List<ChatMessage> messages = [];
  AnalysisType selectedType = AnalysisType.celiac;
  bool isAnalyzing = false;

  //yeni analiz başlatılırsa eski api cevabının ekrana yazılmasını engeller.
  int _requestId = 0;

  Future<void> _pickImage(ImageSource source) async {
    final image = await _picker.pickImage(source: source);

    if (image == null) return;
    await _processImage(image);
  }

  Future<void> _processImage(XFile image) async {
    if (isAnalyzing) return;

    final currentRequestId = ++_requestId;
    final requestType = selectedType;
    final bytes = await image.readAsBytes();
    setState(() {
      isAnalyzing = true;
      messages.add(UserImageMessage(bytes));
      messages.add(
        SystemTextMessage(
          '${requestType.displayName} analizi yapılıyor...',
          isLoading: true,
        ),
      );
    });
//byte, apı(analyzeapi sınıfı)
    try {
      final result = await _api.analyzeImage(
        imageBytes: bytes,
        analysisType: requestType,
      );
      _addMessage(result, currentRequestId);
    } catch (error) {
      _addMessage(
        SystemTextMessage('Analiz sırasında hata oluştu:\n$error'),
        currentRequestId,
      );
    }
  }

  void _addMessage(ChatMessage message, int requestId) {
    if (!mounted || requestId != _requestId) return;
    setState(() {
      isAnalyzing = false;
      _removeLoadingMessage();
      messages.add(message);
    });
  }

  void _removeLoadingMessage() {
    if (messages.isNotEmpty && messages.last is SystemTextMessage) {
      messages.removeLast();
    }
  }

  void _startNewAnalysis() {
    setState(() {
      //devam eden istek varsa cevabı geldiğinde yok sayılır.
      _requestId++;
      isAnalyzing = false;
      messages.clear();
    });
  }

  void _openInfoPage() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const InfoPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2EFE8),
      appBar: AppBar(
        backgroundColor: const Color(0xFF315B52),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Gıda Analizi',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        centerTitle: true,
        actions: [
          if (messages.isNotEmpty)
            IconButton(
              onPressed: _startNewAnalysis,
              icon: const Icon(Icons.refresh),
              tooltip: 'Yeni analiz',
            ),
          IconButton(
            onPressed: _openInfoPage,
            icon: const Icon(Icons.info_outline),
            tooltip: 'Bilgi',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? const EmptyAnalysisView()
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(0, 8, 0, 18),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      return MessageBubble(msg: messages[index]);
                    },
                  ),
          ),
          AnalysisControls(
            selectedType: selectedType,
            isAnalyzing: isAnalyzing,
            onTypeChanged: (type) => setState(() => selectedType = type),
            onCameraTap: () => _pickImage(ImageSource.camera),
            onGalleryTap: () => _pickImage(ImageSource.gallery),
          ),
        ],
      ),
    );
  }
}
