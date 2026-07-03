import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdfx/pdfx.dart';

class SheetViewerPage extends StatefulWidget {
  final String hymnNumber;

  const SheetViewerPage({super.key, required this.hymnNumber});

  @override
  State<SheetViewerPage> createState() => _SheetViewerPageState();
}

class _SheetViewerPageState extends State<SheetViewerPage> {
  PdfController? _pdfController;
  bool _exists = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _checkIfExists();
  }

  @override
  void dispose() {
    // Clean up the controller when leaving the page to prevent memory leaks
    _pdfController?.dispose();
    super.dispose();
  }

  Future<void> _checkIfExists() async {
    final pdfPath = 'assets/sheets/${widget.hymnNumber}.pdf';
    try {
      // Confirm asset file existence
      await rootBundle.load(pdfPath);

      // Initialize controller here instead of in the build method
      _pdfController = PdfController(document: PdfDocument.openAsset(pdfPath));

      setState(() {
        _exists = true;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _exists = false;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: primaryColor,
        title: Text(
          'Hymn ${widget.hymnNumber} Sheet',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 18,
            letterSpacing: -0.5,
          ),
        ),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [primaryColor, primaryColor.withOpacity(0.85)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: Colors.black.withOpacity(0.15),
            child: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 16,
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ),
        centerTitle: true,
      ),
      body: _loading
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
              ),
            )
          : _exists && _pdfController != null
          ? Container(
              color: Colors
                  .grey[100], // Soft gray backing helps white sheet paper pop
              child: PdfView(
                controller: _pdfController!,
                scrollDirection: Axis.vertical,
                physics: const BouncingScrollPhysics(),
              ),
            )
          : _buildEmptyState(),
    );
  }

  // =========================
  // PREMIUM EMPTY STATE UI
  // =========================
  Widget _buildEmptyState() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.08),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.orange.withOpacity(0.15),
                  width: 2,
                ),
              ),
              child: const Icon(
                Icons.music_note_rounded,
                size: 56,
                color: Colors.orange,
              ),
            ),
            const SizedBox(height: 32),
            Text(
              "Sheet Music Coming Soon",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: Theme.of(context).textTheme.titleLarge?.color,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "We're still preparing the musical notation scores for this hymn.\n\nPlease check back in a future update.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                height: 1.6,
                fontWeight: FontWeight.w500,
                color: Theme.of(
                  context,
                ).textTheme.bodySmall?.color?.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).cardColor,
                foregroundColor: Theme.of(context).colorScheme.primary,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: Theme.of(context).dividerColor.withOpacity(0.05),
                  ),
                ),
              ),
              icon: const Icon(Icons.arrow_back_rounded, size: 18),
              label: const Text(
                "Back to Lyrics",
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
