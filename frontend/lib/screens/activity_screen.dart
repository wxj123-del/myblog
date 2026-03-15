import 'dart:async';
import 'dart:typed_data';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../config/api.dart';
import '../config/theme.dart';
import '../providers/theme_provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../widgets/nav_bar.dart';
import '../widgets/footer.dart';

class _PickedImage {
  final String name;
  final Uint8List bytes;
  const _PickedImage({required this.name, required this.bytes});
}

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});
  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  final ApiService _api = ApiService();
  List<dynamic> _activities = [];
  bool _loading = true;

  final _contentCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  String _mood = 'happy';
  List<_PickedImage> _pickedImages = [];
  bool _publishing = false;
  String? _error;

  static const _moods = {
    'happy': '\u{1F60A}',
    'excited': '\u{1F389}',
    'thinking': '\u{1F914}',
    'travel': '\u{2708}\u{FE0F}',
    'food': '\u{1F35C}',
    'coding': '\u{1F4BB}',
    'music': '\u{1F3B5}',
    'sport': '\u{26BD}',
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _contentCtrl.dispose();
    _locationCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final r = await _api.getActivities();
      if (mounted) setState(() {
        _activities = r['data']?['records'] ?? [];
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pickImages() async {
    final completer = Completer<List<_PickedImage>>();
    final input = html.FileUploadInputElement()
      ..accept = 'image/*'
      ..multiple = true;
    input.click();

    input.onChange.listen((_) async {
      final files = input.files;
      if (files == null || files.isEmpty) {
        completer.complete([]);
        return;
      }
      final results = <_PickedImage>[];
      for (final file in files) {
        final reader = html.FileReader();
        final fileCompleter = Completer<Uint8List>();
        reader.onLoadEnd.listen((_) {
          final data = reader.result;
          if (data is Uint8List) {
            fileCompleter.complete(data);
          } else if (data is List<int>) {
            fileCompleter.complete(Uint8List.fromList(data));
          } else if (data is String) {
            // readAsArrayBuffer shouldn't return string, but just in case
            fileCompleter.complete(Uint8List(0));
          } else {
            fileCompleter.complete(Uint8List(0));
          }
        });
        reader.onError.listen((_) => fileCompleter.complete(Uint8List(0)));
        reader.readAsArrayBuffer(file);
        final bytes = await fileCompleter.future;
        if (bytes.isNotEmpty) {
          results.add(_PickedImage(name: file.name, bytes: bytes));
        }
      }
      completer.complete(results);
    });

    // Timeout in case user cancels
    final picked = await completer.future.timeout(
      const Duration(minutes: 5),
      onTimeout: () => <_PickedImage>[],
    );

    if (mounted && picked.isNotEmpty) {
      setState(() => _pickedImages.addAll(picked));
    }
  }

  Future<void> _publish() async {
    final content = _contentCtrl.text.trim();
    if (content.isEmpty && _pickedImages.isEmpty) {
      setState(() => _error = '\u8bf7\u8f93\u5165\u5185\u5bb9\u6216\u9009\u62e9\u56fe\u7247');
      return;
    }

    setState(() { _publishing = true; _error = null; });
    try {
      List<String> imageUrls = [];
      for (final img in _pickedImages) {
        final r = await _api.uploadImage(img.bytes, img.name);
        final url = r['data']?['url'];
        if (url != null) imageUrls.add(url.toString());
      }

      await _api.createActivity({
        'content': content,
        'images': imageUrls.join(','),
        'location': _locationCtrl.text.trim(),
        'mood': _mood,
      });

      _contentCtrl.clear();
      _locationCtrl.clear();
      setState(() { _pickedImages = []; _mood = 'happy'; });
      await _load();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('\u53d1\u5e03\u6210\u529f\uff01')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = '\u53d1\u5e03\u5931\u8d25: $e');
      }
    } finally {
      if (mounted) setState(() => _publishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ThemeProvider>().colors;
    final auth = context.watch<AuthProvider>();
    final w = MediaQuery.of(context).size.width;
    final cw = w > 700 ? 700.0 : w;

    return Scaffold(
      body: Column(children: [
        const NavBar(),
        Expanded(child: SingleChildScrollView(child: Column(children: [
          // Banner
          FadeIn(child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
            child: Column(children: [
              const Text('\u{1F4F8}', style: TextStyle(fontSize: 40)),
              const SizedBox(height: 8),
              ShaderMask(
                shaderCallback: (b) => const LinearGradient(colors: [BrandColors.primary, BrandColors.accent]).createShader(b),
                child: const Text('\u6d3b\u52a8', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 2)),
              ),
              const SizedBox(height: 8),
              Text('\u8bb0\u5f55\u751f\u6d3b\u4e2d\u7684\u7cbe\u5f69\u77ac\u95f4', style: TextStyle(color: c.textSecondary, fontSize: 14)),
            ]),
          )),

          // Admin publish card
          if (auth.isAdmin)
            Center(child: SizedBox(width: cw, child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: FadeInUp(child: _buildPublishCard(c)),
            ))),

          const SizedBox(height: 16),

          // Activity list
          Center(child: SizedBox(width: cw, child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _loading
                ? const Padding(padding: EdgeInsets.all(60), child: Center(child: CircularProgressIndicator(strokeWidth: 2)))
                : _activities.isEmpty
                    ? Padding(padding: const EdgeInsets.all(60), child: Column(children: [
                        Icon(Icons.photo_camera_outlined, size: 56, color: c.textSecondary.withOpacity(0.3)),
                        const SizedBox(height: 16),
                        Text('\u8fd8\u6ca1\u6709\u6d3b\u52a8', style: TextStyle(color: c.textSecondary, fontSize: 16)),
                      ]))
                    : Column(children: _activities.asMap().entries.map((e) =>
                        FadeInUp(delay: Duration(milliseconds: e.key * 80), child: _buildActivityCard(c, e.value, auth.isAdmin))
                      ).toList()),
          ))),

          const SizedBox(height: 32),
          const Footer(),
        ]))),
      ]),
    );
  }

  Widget _buildPublishCard(AppColors c) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: c.card, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.edit_outlined, size: 18, color: BrandColors.primary),
          const SizedBox(width: 8),
          Text('\u53d1\u5e03\u6d3b\u52a8', style: TextStyle(color: c.text, fontSize: 16, fontWeight: FontWeight.w600)),
        ]),
        const SizedBox(height: 16),

        TextField(
          controller: _contentCtrl,
          maxLines: 3,
          style: TextStyle(color: c.text, fontSize: 14),
          decoration: InputDecoration(
            hintText: '\u8bb0\u5f55\u6b64\u523b\u7684\u60f3\u6cd5...',
            hintStyle: TextStyle(color: c.textSecondary),
            filled: true, fillColor: c.bg,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: c.border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: c.border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: BrandColors.primary)),
          ),
        ),
        const SizedBox(height: 12),

        // Picked images preview
        if (_pickedImages.isNotEmpty) ...[
          SizedBox(height: 100, child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _pickedImages.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) => Stack(children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.memory(_pickedImages[i].bytes, width: 100, height: 100, fit: BoxFit.cover),
              ),
              Positioned(top: 4, right: 4, child: GestureDetector(
                onTap: () => setState(() => _pickedImages.removeAt(i)),
                child: Container(
                  width: 22, height: 22,
                  decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                  child: const Icon(Icons.close, size: 14, color: Colors.white),
                ),
              )),
            ]),
          )),
          const SizedBox(height: 12),
        ],

        // Error message
        if (_error != null) ...[
          Text(_error!, style: const TextStyle(color: BrandColors.error, fontSize: 13)),
          const SizedBox(height: 8),
        ],

        // Bottom row
        Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
          SizedBox(width: 160, height: 40, child: TextField(
            controller: _locationCtrl,
            style: TextStyle(color: c.text, fontSize: 13),
            decoration: InputDecoration(
              hintText: '\u4f4d\u7f6e',
              hintStyle: TextStyle(color: c.textSecondary, fontSize: 13),
              prefixIcon: Icon(Icons.location_on_outlined, size: 18, color: c.textSecondary),
              filled: true, fillColor: c.bg,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: c.border)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: c.border)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: BrandColors.primary)),
            ),
          )),

          Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: c.bg, borderRadius: BorderRadius.circular(10),
              border: Border.all(color: c.border),
            ),
            child: DropdownButtonHideUnderline(child: DropdownButton<String>(
              value: _mood,
              dropdownColor: c.card,
              items: _moods.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value, style: const TextStyle(fontSize: 18)))).toList(),
              onChanged: (v) { if (v != null) setState(() => _mood = v); },
            )),
          ),

          SizedBox(height: 40, child: OutlinedButton.icon(
            onPressed: _pickImages,
            icon: const Icon(Icons.image_outlined, size: 18),
            label: Text(_pickedImages.isEmpty ? '\u56fe\u7247' : '\u56fe\u7247(${_pickedImages.length})', style: const TextStyle(fontSize: 13)),
            style: OutlinedButton.styleFrom(
              foregroundColor: c.textSecondary,
              side: BorderSide(color: c.border),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          )),

          SizedBox(height: 40, child: FilledButton(
            onPressed: _publishing ? null : _publish,
            style: FilledButton.styleFrom(
              backgroundColor: BrandColors.primary,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: _publishing
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                : const Text('\u53d1\u5e03', style: TextStyle(fontWeight: FontWeight.w600)),
          )),
        ]),
      ]),
    );
  }

  Widget _buildActivityCard(AppColors c, dynamic activity, bool isAdmin) {
    final content = activity['content'] ?? '';
    final imagesStr = activity['images'] ?? '';
    final images = imagesStr.toString().isNotEmpty ? imagesStr.split(',').where((s) => s.isNotEmpty).toList() : <String>[];
    final location = activity['location'] ?? '';
    final mood = activity['mood'] ?? 'happy';
    final createdAt = activity['createdAt'];
    final id = activity['id'] is int ? activity['id'] as int : int.tryParse(activity['id'].toString()) ?? 0;

    String timeText = '';
    if (createdAt != null) {
      try {
        final d = DateTime.tryParse(createdAt.toString());
        if (d != null) timeText = timeago.format(d, locale: 'zh');
      } catch (_) {
        timeText = createdAt.toString();
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: c.card, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
            clipBehavior: Clip.antiAlias,
            child: Image.network('/images/avatar.jpg', fit: BoxFit.cover, width: 40, height: 40,
              errorBuilder: (_, __, ___) => Container(
                decoration: const BoxDecoration(gradient: LinearGradient(colors: [BrandColors.primary, BrandColors.secondary])),
                child: const Center(child: Text('V', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text('VON', style: TextStyle(color: c.text, fontWeight: FontWeight.w600, fontSize: 14)),
              const SizedBox(width: 6),
              Text(_moods[mood] ?? '\u{1F60A}', style: const TextStyle(fontSize: 16)),
            ]),
            Row(children: [
              Text(timeText, style: TextStyle(color: c.textSecondary, fontSize: 12)),
              if (location.isNotEmpty) ...[
                Text(' \u00b7 ', style: TextStyle(color: c.textSecondary, fontSize: 12)),
                Icon(Icons.location_on_outlined, size: 12, color: c.textSecondary),
                const SizedBox(width: 2),
                Text(location, style: TextStyle(color: c.textSecondary, fontSize: 12)),
              ],
            ]),
          ])),
          if (isAdmin)
            IconButton(
              onPressed: () async {
                await _api.deleteActivity(id);
                await _load();
              },
              icon: Icon(Icons.delete_outline, size: 18, color: c.textSecondary),
              splashRadius: 18,
            ),
        ]),

        if (content.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(content, style: TextStyle(color: c.text, fontSize: 15, height: 1.7)),
        ],

        if (images.isNotEmpty) ...[
          const SizedBox(height: 14),
          _buildImageGrid(c, images),
        ],
      ]),
    );
  }

  Widget _buildImageGrid(AppColors c, List<String> images) {
    final baseUrl = ApiConfig.baseUrl.replaceAll('/api', '');
    if (images.length == 1) {
      return GestureDetector(
        onTap: () => _showImage(context, '$baseUrl${images[0]}'),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 400),
            child: Image.network('$baseUrl${images[0]}', fit: BoxFit.cover, width: double.infinity,
              errorBuilder: (_, __, ___) => Container(height: 200, color: c.bg, child: Icon(Icons.broken_image, color: c.textSecondary)),
            ),
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: images.length == 2 ? 2 : 3,
        crossAxisSpacing: 6, mainAxisSpacing: 6,
      ),
      itemCount: images.length > 9 ? 9 : images.length,
      itemBuilder: (_, i) => GestureDetector(
        onTap: () => _showImage(context, '$baseUrl${images[i]}'),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network('$baseUrl${images[i]}', fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(color: c.bg, child: Icon(Icons.broken_image, color: c.textSecondary)),
          ),
        ),
      ),
    );
  }

  void _showImage(BuildContext context, String url) {
    showDialog(context: context, builder: (_) => Dialog(
      backgroundColor: Colors.transparent,
      child: GestureDetector(
        onTap: () => Navigator.of(context).pop(),
        child: InteractiveViewer(
          child: Image.network(url, fit: BoxFit.contain),
        ),
      ),
    ));
  }
}
