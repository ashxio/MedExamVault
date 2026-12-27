import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';

import '../../widgets/app_button.dart';
import '../../widgets/app_header.dart';

class PDFViewerScreen extends StatefulWidget {
  final String resourceTitle;
  final String resourceTypeLabel;
  final String assetPath;
  final VoidCallback onBackToCategories;

  const PDFViewerScreen({
    super.key,
    required this.resourceTitle,
    required this.resourceTypeLabel,
    required this.assetPath,
    required this.onBackToCategories,
  });

  @override
  State<PDFViewerScreen> createState() => _PDFViewerScreenState();
}

class _PDFViewerScreenState extends State<PDFViewerScreen> {
  PdfController? _controller;
  PdfControllerPinch? _pinchController;
  Object? _loadError;

  @override
  void initState() {
    super.initState();
    final document = PdfDocument.openAsset(widget.assetPath);
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.windows) {
      _controller = PdfController(document: document);
    } else {
      _pinchController = PdfControllerPinch(document: document);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    _pinchController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loadError != null) {
      return ResourceErrorScreen(
        onBackToCategories: widget.onBackToCategories,
      );
    }

    return Scaffold(
      appBar: const AppHeader(title: 'PDF Viewer'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.resourceTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.resourceTypeLabel,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: _buildPdfView(),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: ValueListenableBuilder<int>(
                valueListenable: _pageListenable,
                builder: (context, page, _) {
                  final pageCount =
                      _pinchController?.pagesCount ?? _controller?.pagesCount;
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        tooltip: 'Previous page',
                        onPressed: page > 1 ? () => _goToPreviousPage() : null,
                        icon: const Icon(Icons.chevron_left),
                      ),
                      Text(
                        'Page $page of ${pageCount ?? '…'}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      IconButton(
                        tooltip: 'Next page',
                        onPressed: pageCount != null && page < pageCount
                            ? () => _goToNextPage()
                            : null,
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  ValueListenable<int> get _pageListenable =>
      _pinchController?.pageListenable ?? _controller!.pageListenable;

  Widget _buildPdfView() {
    final pinchController = _pinchController;
    if (pinchController != null) {
      return PdfViewPinch(
        controller: pinchController,
        onDocumentLoaded: _handleDocumentLoaded,
        onDocumentError: _handleDocumentError,
        builders: PdfViewPinchBuilders<DefaultBuilderOptions>(
          options: const DefaultBuilderOptions(),
          documentLoaderBuilder: (_) => const Center(
            child: CircularProgressIndicator(),
          ),
          errorBuilder: (_, __) => const SizedBox.expand(),
        ),
      );
    }

    return PdfView(
      controller: _controller!,
      scrollDirection: Axis.vertical,
      pageSnapping: false,
      onDocumentLoaded: _handleDocumentLoaded,
      onDocumentError: _handleDocumentError,
      builders: PdfViewBuilders<DefaultBuilderOptions>(
        options: const DefaultBuilderOptions(),
        documentLoaderBuilder: (_) => const Center(
          child: CircularProgressIndicator(),
        ),
        errorBuilder: (_, __) => const SizedBox.expand(),
      ),
    );
  }

  void _handleDocumentLoaded(PdfDocument _) {
    if (mounted) {
      setState(() {});
    }
  }

  void _handleDocumentError(Object error) {
    if (mounted) {
      setState(() => _loadError = error);
    }
  }

  Future<void> _goToPreviousPage() {
    const duration = Duration(milliseconds: 200);
    final pinchController = _pinchController;
    if (pinchController != null) {
      return pinchController.previousPage(
        duration: duration,
        curve: Curves.easeOut,
      );
    }
    return _controller!.previousPage(
      duration: duration,
      curve: Curves.easeOut,
    );
  }

  Future<void> _goToNextPage() {
    const duration = Duration(milliseconds: 200);
    final pinchController = _pinchController;
    if (pinchController != null) {
      return pinchController.nextPage(
        duration: duration,
        curve: Curves.easeOut,
      );
    }
    return _controller!.nextPage(
      duration: duration,
      curve: Curves.easeOut,
    );
  }
}

class ResourceErrorScreen extends StatelessWidget {
  final VoidCallback onBackToCategories;

  const ResourceErrorScreen({
    super.key,
    required this.onBackToCategories,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppHeader(title: 'Resource Unavailable'),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Resource isn't available.",
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Text(
              "This resource isn't available. Please try another one.",
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            AppButton(
              label: 'Try Another Resource',
              onPressed: onBackToCategories,
            ),
          ],
        ),
      ),
    );
  }
}
