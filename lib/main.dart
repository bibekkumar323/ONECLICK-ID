import 'dart:io' show File, Directory;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdfx/pdfx.dart' as pdfx;

const String kDocsBox = 'docs_box';
const int kFreeLimit = 4;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox(kDocsBox);
  runApp(const OneClickIDApp());
}

class OneClickIDApp extends StatelessWidget {
  const OneClickIDApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'OneClick ID',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: const HomeScreen(),
    );
  }
}

class DocItem {
  final String id;
  final String title;
  final String category;
  final String filePath;
  final String fileType; // "image" | "pdf"
  final bool isQuickShow;

  DocItem({
    required this.id,
    required this.title,
    required this.category,
    required this.filePath,
    required this.fileType,
    this.isQuickShow = false,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'category': category,
    'filePath': filePath,
    'fileType': fileType,
    'isQuickShow': isQuickShow,
  };

  static DocItem fromMap(Map m) => DocItem(
    id: (m['id'] ?? '') as String,
    title: (m['title'] ?? '') as String,
    category: (m['category'] ?? 'Other') as String,
    filePath: (m['filePath'] ?? '') as String,
    fileType: (m['fileType'] ?? 'image') as String,
    isQuickShow: (m['isQuickShow'] ?? false) as bool,
  );
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const categories = [
    'Passport',
    'Driving Licence',
    'BRP / Residence',
    'National ID',
    'Certificates',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    final box = Hive.box(kDocsBox);

    return ValueListenableBuilder(
      valueListenable: box.listenable(),
      builder: (context, _, _) {
        final docs = box.values
            .map((e) => DocItem.fromMap(Map<String, dynamic>.from(e)))
            .toList();

        int countFor(String c) => docs.where((d) => d.category == c).length;

        return Scaffold(
          appBar: AppBar(title: const Text('OneClick ID'), centerTitle: true),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddDocumentScreen()),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Add'),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search (next step)',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  enabled: false,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Quick Show (next step)')),
                      );
                    },
                    icon: const Icon(Icons.flash_on),
                    label: const Text('Quick Show'),
                  ),
                ),
                const SizedBox(height: 16),

                Expanded(
                  child: GridView.builder(
                    itemCount: categories.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 1.25,
                        ),
                    itemBuilder: (context, i) {
                      final c = categories[i];
                      final n = countFor(c);
                      return InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CategoryListScreen(category: c),
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.black12),
                          ),
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.folder, size: 30),
                              const Spacer(),
                              Text(
                                c,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$n docs',
                                style: const TextStyle(color: Colors.black54),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Ad placeholder
                Container(
                  height: 56,
                  width: double.infinity,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.black12,
                  ),
                  child: Text(
                    'Free: ${docs.length}/$kFreeLimit docs • Ad Banner (later)',
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class CategoryListScreen extends StatelessWidget {
  final String category;
  const CategoryListScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final box = Hive.box(kDocsBox);

    return ValueListenableBuilder(
      valueListenable: box.listenable(),
      builder: (context, _, _) {
        final docs = box.values
            .map((e) => DocItem.fromMap(Map<String, dynamic>.from(e)))
            .where((d) => d.category == category)
            .toList();

        return Scaffold(
          appBar: AppBar(title: Text(category)),
          body: docs.isEmpty
              ? const Center(child: Text('No documents yet. Tap + Add.'))
              : ListView.separated(
                  itemCount: docs.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final d = docs[i];
                    return ListTile(
                      title: Text(d.title),
                      subtitle: Text(d.fileType.toUpperCase()),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () async {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Delete Document?'),
                              content: Text(
                                'Delete "${d.title}"? This cannot be undone.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  style: TextButton.styleFrom(
                                    foregroundColor: Colors.red,
                                  ),
                                  child: const Text('Delete'),
                                ),
                              ],
                            ),
                          );

                          if (confirmed != true) return;

                          try {
                            await Hive.box(kDocsBox).delete(d.id);
                            final f = File(d.filePath);
                            if (await f.exists()) {
                              await f.delete();
                            }
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Document deleted ✅'),
                              ),
                            );
                          } catch (e) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Error deleting document: $e'),
                              ),
                            );
                          }
                        },
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PreviewScreen(
                              path: d.filePath,
                              type: d.fileType == 'pdf'
                                  ? PreviewType.pdf
                                  : PreviewType.image,
                              allowSave: false,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
        );
      },
    );
  }
}

class AddDocumentScreen extends StatelessWidget {
  const AddDocumentScreen({super.key});

  Future<void> _importFromGallery(BuildContext context) async {
    try {
      final picker = ImagePicker();
      final XFile? picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked == null) return;

      final pickedFile = File(picked.path);
      if (!await pickedFile.exists()) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Image file not found')));
        return;
      }

      if (!context.mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PreviewScreen(
            path: picked.path,
            type: PreviewType.image,
            allowSave: true,
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error importing image: $e')));
    }
  }

  Future<void> _importPdf(BuildContext context) async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );
      if (result == null || result.files.isEmpty) return;
      final path = result.files.single.path;
      if (path == null) return;

      if (!context.mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              PreviewScreen(path: path, type: PreviewType.pdf, allowSave: true),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error picking PDF: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Document')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _tile(
              icon: Icons.camera_alt,
              title: 'Scan with Camera',
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Camera scan (next)')),
              ),
            ),
            const SizedBox(height: 12),
            _tile(
              icon: Icons.image,
              title: 'Import from Gallery',
              onTap: () => _importFromGallery(context),
            ),
            const SizedBox(height: 12),
            _tile(
              icon: Icons.picture_as_pdf,
              title: 'Import PDF',
              onTap: () => _importPdf(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        height: 72,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.black12),
        ),
        child: Row(
          children: [
            Icon(icon, size: 28),
            const SizedBox(width: 16),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}

enum PreviewType { image, pdf }

class PreviewScreen extends StatefulWidget {
  final String path;
  final PreviewType type;
  final bool allowSave;

  const PreviewScreen({
    super.key,
    required this.path,
    required this.type,
    required this.allowSave,
  });

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  final titleCtrl = TextEditingController(text: 'My Document');
  String category = HomeScreen.categories.first;

  @override
  void dispose() {
    titleCtrl.dispose();
    super.dispose();
  }

  Future<String> _copyIntoAppVault(String originalPath) async {
    if (kIsWeb) {
      throw Exception('Saving to vault is not supported on web.');
    }

    try {
      final origFile = File(originalPath);
      if (!await origFile.exists()) {
        throw Exception('Source file does not exist: $originalPath');
      }

      final appDir = await getApplicationDocumentsDirectory();
      final vaultDir = Directory('${appDir.path}/vault');
      if (!await vaultDir.exists()) {
        await vaultDir.create(recursive: true);
      }

      final ext = originalPath.split('.').last;
      final newPath =
          '${vaultDir.path}/${DateTime.now().millisecondsSinceEpoch}.$ext';
      await origFile.copy(newPath);
      return newPath;
    } catch (e) {
      throw Exception('Failed to copy file to vault: $e');
    }
  }

  Future<void> _save() async {
    try {
      if (kIsWeb) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Save to vault is not supported on web. Use desktop or mobile to save documents.',
            ),
          ),
        );
        return;
      }

      final box = Hive.box(kDocsBox);

      if (box.length >= kFreeLimit) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Free limit reached ($kFreeLimit). Upgrade later.'),
          ),
        );
        return;
      }

      final savedPath = await _copyIntoAppVault(widget.path);

      final id = DateTime.now().microsecondsSinceEpoch.toString();
      final doc = DocItem(
        id: id,
        title: titleCtrl.text.trim().isEmpty
            ? 'My Document'
            : titleCtrl.text.trim(),
        category: category,
        filePath: savedPath,
        fileType: widget.type == PreviewType.pdf ? 'pdf' : 'image',
      );

      await box.put(id, doc.toMap());

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Saved to vault ✅')));

      // Pop all routes to return to home screen
      if (mounted && Navigator.canPop(context)) {
        Navigator.popUntil(context, (route) => route.isFirst);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error saving document: $e')));
    }
  }

  Future<pdfx.PdfDocument> _loadPdfDocument() async {
    if (kIsWeb) {
      throw Exception('PDF preview is not supported on web.');
    }

    final file = File(widget.path);
    if (!await file.exists()) {
      throw Exception('PDF file not found: ${widget.path}');
    }

    try {
      return await pdfx.PdfDocument.openFile(widget.path);
    } catch (e) {
      final bytes = await file.readAsBytes();
      return await pdfx.PdfDocument.openData(bytes);
    }
  }

  Widget _buildPdfViewer() {
    // Web doesn't support file access for PDFs - show placeholder
    if (kIsWeb) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.picture_as_pdf, size: 48),
              const SizedBox(height: 16),
              const Text(
                'PDF Preview\n\nWeb version shows file info only\nDesktop/Mobile: Full PDF support',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    return FutureBuilder<pdfx.PdfDocument>(
      future: _loadPdfDocument(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError || snapshot.data == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.picture_as_pdf, size: 48),
                  const SizedBox(height: 16),
                  Text(
                    'PDF Failed to load:\n${snapshot.error ?? 'Unknown error'}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),
          );
        }

        final doc = snapshot.data!;
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.picture_as_pdf, size: 48),
                const SizedBox(height: 16),
                Text(
                  'PDF Loaded ✅\n\n${doc.pagesCount} pages\n\nSwipe to navigate',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Get filename - handle both desktop and web paths
    final fileName = widget.path.split('/').last.split('\\').last;

    return Scaffold(
      appBar: AppBar(title: const Text('Preview')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(fileName, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: widget.type == PreviewType.image
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.file(
                          File(widget.path),
                          fit: BoxFit.contain,
                        ),
                      )
                    : _buildPdfViewer(),
              ),
            ),
            const SizedBox(height: 12),

            if (widget.allowSave) ...[
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: category,
                items: HomeScreen.categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => category = v ?? category),
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              if (kIsWeb)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text(
                    'Saving to vault is not supported on web. Use desktop or mobile to save documents.',
                    style: TextStyle(color: Colors.redAccent),
                  ),
                ),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: kIsWeb ? null : _save,
                  icon: const Icon(Icons.lock),
                  label: const Text('Save to Vault'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
