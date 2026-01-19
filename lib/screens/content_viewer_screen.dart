import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'dart:io';
import '../constants/colors.dart';
import '../models/content.dart';
import '../providers/app_provider.dart';

/// Content viewer screen - displays PDF, Video, YouTube, or URL content
class ContentViewerScreen extends StatefulWidget {
  final Content content;

  const ContentViewerScreen({super.key, required this.content});

  @override
  State<ContentViewerScreen> createState() => _ContentViewerScreenState();
}

class _ContentViewerScreenState extends State<ContentViewerScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  String? _contentPath;

  // Video player
  VideoPlayerController? _videoController;
  ChewieController? _chewieController;

  // PDF
  int _pdfPages = 0;
  int _currentPage = 0;

  // WebView
  WebViewController? _webViewController;

  @override
  void initState() {
    super.initState();
    _loadContent();
  }

  Future<void> _loadContent() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final provider = context.read<AppProvider>();

      switch (widget.content.contentType) {
        case ContentType.pdf:
        case ContentType.video:
          // Get decrypted file path
          _contentPath = await provider.getContentFile(widget.content);
          if (_contentPath == null) {
            throw Exception('Failed to load content file');
          }

          if (widget.content.contentType == ContentType.video) {
            await _initializeVideo();
          }
          break;

        case ContentType.youtube:
        case ContentType.url:
          _contentPath = widget.content.url;
          if (_contentPath == null || _contentPath!.isEmpty) {
            throw Exception('No URL provided');
          }
          _initializeWebView();
          break;
      }

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _initializeVideo() async {
    _videoController = VideoPlayerController.file(File(_contentPath!));
    await _videoController!.initialize();

    _chewieController = ChewieController(
      videoPlayerController: _videoController!,
      autoPlay: true,
      looping: false,
      aspectRatio: _videoController!.value.aspectRatio,
      allowFullScreen: true,
      allowMuting: true,
      showControls: true,
      placeholder: Container(
        color: Colors.black,
        child: const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      ),
      materialProgressColors: ChewieProgressColors(
        playedColor: AppColors.primary,
        handleColor: AppColors.primary,
        backgroundColor: AppColors.surfaceLight,
        bufferedColor: AppColors.primary.withOpacity(0.3),
      ),
    );
  }

  void _initializeWebView() {
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(AppColors.background)
      ..loadRequest(Uri.parse(_contentPath!));
  }

  @override
  void dispose() {
    _videoController?.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        title: Text(widget.content.title, style: const TextStyle(fontSize: 16)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          // Content type badge
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: _getTypeColor().withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_getTypeIcon(), size: 16, color: _getTypeColor()),
                const SizedBox(width: 6),
                Text(
                  widget.content.contentType.displayName,
                  style: TextStyle(
                    color: _getTypeColor(),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: AppColors.primary),
            SizedBox(height: 16),
            Text(
              'Loading content...',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: AppColors.error.withOpacity(0.7),
            ),
            const SizedBox(height: 16),
            const Text(
              'Failed to load content',
              style: TextStyle(
                color: AppColors.error,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                _errorMessage!,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadContent,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    switch (widget.content.contentType) {
      case ContentType.pdf:
        return _buildPdfViewer();
      case ContentType.video:
        return _buildVideoPlayer();
      case ContentType.youtube:
      case ContentType.url:
        return _buildWebView();
    }
  }

  Widget _buildPdfViewer() {
    return Stack(
      children: [
        PDFView(
          filePath: _contentPath!,
          enableSwipe: true,
          swipeHorizontal: false,
          autoSpacing: true,
          pageFling: true,
          pageSnap: true,
          fitPolicy: FitPolicy.BOTH,
          preventLinkNavigation: false,
          onRender: (pages) {
            setState(() {
              _pdfPages = pages ?? 0;
            });
          },
          onPageChanged: (page, total) {
            setState(() {
              _currentPage = page ?? 0;
            });
          },
          onError: (error) {
            setState(() {
              _errorMessage = error.toString();
            });
          },
        ),

        // Page indicator
        if (_pdfPages > 0)
          Positioned(
            bottom: 16,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Page ${_currentPage + 1} of $_pdfPages',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildVideoPlayer() {
    if (_chewieController == null) {
      return const Center(
        child: Text(
          'Video player not initialized',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    return Container(
      color: Colors.black,
      child: Center(child: Chewie(controller: _chewieController!)),
    );
  }

  Widget _buildWebView() {
    if (_webViewController == null) {
      return const Center(
        child: Text(
          'WebView not initialized',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    return WebViewWidget(controller: _webViewController!);
  }

  Color _getTypeColor() {
    switch (widget.content.contentType) {
      case ContentType.pdf:
        return AppColors.pdf;
      case ContentType.video:
        return AppColors.video;
      case ContentType.youtube:
        return AppColors.youtube;
      case ContentType.url:
        return AppColors.url;
    }
  }

  IconData _getTypeIcon() {
    switch (widget.content.contentType) {
      case ContentType.pdf:
        return Icons.picture_as_pdf;
      case ContentType.video:
        return Icons.play_circle_filled;
      case ContentType.youtube:
        return Icons.smart_display;
      case ContentType.url:
        return Icons.link;
    }
  }
}
