import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_theme.dart';
import '../../data/datasources/supabase_remote_data_source.dart';
import '../../domain/entities/submission.dart';

class SubmissionReviewDialog extends StatefulWidget {
  final Submission submission;
  final Function(String newStatus) onStatusChanged;

  const SubmissionReviewDialog({
    super.key,
    required this.submission,
    required this.onStatusChanged,
  });

  @override
  State<SubmissionReviewDialog> createState() => _SubmissionReviewDialogState();
}

class _SubmissionReviewDialogState extends State<SubmissionReviewDialog> {
  late String _currentStatus;
  String _fullSynopsis = '';
  String _fullPdfUrl = '';
  String _fullTitle = '';
  String _fullGenre = '';
  String _fullPhone = '';
  bool _isLoadingDetails = true;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.submission.status;
    _fullSynopsis = widget.submission.synopsis;
    _fullPdfUrl = widget.submission.pdfDocumentUrl;
    _fullTitle = widget.submission.title;
    _fullGenre = widget.submission.genre;
    _fullPhone = widget.submission.phone;

    _fetchFullDetails();
  }

  Future<void> _fetchFullDetails() async {
    if (_fullSynopsis.isEmpty || _fullPdfUrl.isEmpty) {
      try {
        final ds = Get.find<SupabaseRemoteDataSource>();
        final detail = await ds.getSubmissionById(widget.submission.id);
        if (detail != null && mounted) {
          setState(() {
            _fullSynopsis = detail['synopsis']?.toString() ?? _fullSynopsis;
            _fullPdfUrl = detail['pdfDocumentUrl']?.toString() ??
                detail['pdf_document_url']?.toString() ??
                detail['pdf_url']?.toString() ??
                _fullPdfUrl;
            _fullTitle = detail['title']?.toString() ??
                detail['book_title']?.toString() ??
                detail['judul_naskah']?.toString() ??
                _fullTitle;
            _fullGenre = detail['genre']?.toString() ?? _fullGenre;
            _fullPhone = detail['whatsapp']?.toString() ??
                detail['phone']?.toString() ??
                detail['no_wa']?.toString() ??
                detail['phone_number']?.toString() ??
                _fullPhone;
            _isLoadingDetails = false;
          });
          return;
        }
      } catch (_) {}
    }

    if (mounted) {
      setState(() {
        _isLoadingDetails = false;
      });
    }
  }

  String _getDocumentPath(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return '';
    final uri = Uri.tryParse(trimmed);
    if (uri != null && uri.path.isNotEmpty) {
      return uri.path.toLowerCase();
    }
    return trimmed.split('?').first.split('#').first.toLowerCase();
  }

  bool _isWordDocument(String url) {
    final path = _getDocumentPath(url);
    return path.endsWith('.docx') || path.endsWith('.doc');
  }

  bool _isPdfDocument(String url) {
    final path = _getDocumentPath(url);
    return path.endsWith('.pdf');
  }

  String _getDocumentButtonLabel(String url) {
    if (_isWordDocument(url)) return 'Naskah Word';
    if (_isPdfDocument(url)) return 'Naskah PDF';
    return 'File Naskah';
  }

  String _getDocumentDisplayTitle(String url) {
    final path = _getDocumentPath(url);
    if (path.endsWith('.docx')) return 'Berkas Naskah (.docx)';
    if (path.endsWith('.doc')) return 'Berkas Naskah (.doc)';
    if (path.endsWith('.pdf')) return 'Berkas Naskah (.pdf)';
    return 'Berkas Naskah';
  }

  IconData _getDocumentButtonIcon(String url) {
    if (_isWordDocument(url)) return LucideIcons.download;
    return LucideIcons.externalLink;
  }

  Color _getDocumentAccentColor(String url) {
    if (_isWordDocument(url)) return const Color(0xFF2563EB);
    if (_isPdfDocument(url)) return Colors.redAccent;
    return AppTheme.primaryColor;
  }

  Future<void> _openUrl(String url) async {
    if (url.trim().isEmpty) return;
    try {
      final uri = Uri.parse(url.trim());
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
        webOnlyWindowName: '_blank',
      );
    } catch (_) {}
  }

  Future<void> _openWhatsApp(String phone) async {
    if (phone.trim().isEmpty) return;
    String cleanNumber = phone.replaceAll(RegExp(r'\D'), '');
    if (cleanNumber.startsWith('08')) {
      cleanNumber = '62${cleanNumber.substring(1)}';
    }
    final url = 'https://wa.me/$cleanNumber';
    _openUrl(url);
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    final month = months[local.month - 1];
    final year = local.year.toString();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day $month $year, $hour:$minute WIB';
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'accepted':
      case 'diterima':
      case 'approved':
        return const Color(0xFF10B981);
      case 'rejected':
      case 'ditolak':
        return Colors.redAccent;
      case 'pending':
      case 'menunggu':
      default:
        return Colors.orangeAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(_currentStatus);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      elevation: 16,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 700, maxHeight: 750),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Dialog Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    LucideIcons.fileText,
                    color: AppTheme.primaryColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Review Pengajuan Naskah',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'ID: ${widget.submission.id}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    _currentStatus.toUpperCase(),
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => Get.back(),
                  icon: const Icon(LucideIcons.x, size: 20, color: AppTheme.textSecondary),
                  tooltip: 'Tutup',
                ),
              ],
            ),

            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 16),

            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Judul Naskah & Genre Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppTheme.primaryColor.withValues(alpha: 0.2)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const Text(
                                'JUDUL NASKAH',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primaryColor,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.indigo.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.indigo.withValues(alpha: 0.2)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(LucideIcons.tag, size: 12, color: Colors.indigo),
                                    const SizedBox(width: 5),
                                    Text(
                                      'Genre: ${_fullGenre.isNotEmpty ? _fullGenre : '-'}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.indigo,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _fullTitle.isNotEmpty ? _fullTitle : '-',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Sender Info Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.inputFillColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppTheme.borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const CircleAvatar(
                                radius: 22,
                                backgroundColor: Colors.white,
                                child: Icon(LucideIcons.user, size: 22, color: AppTheme.primaryColor),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.submission.senderName,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Wrap(
                                      spacing: 12,
                                      runSpacing: 4,
                                      children: [
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(LucideIcons.mail, size: 13, color: AppTheme.textSecondary),
                                            const SizedBox(width: 4),
                                            Text(
                                              widget.submission.email,
                                              style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                                            ),
                                          ],
                                        ),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(LucideIcons.calendar, size: 13, color: AppTheme.textMuted),
                                            const SizedBox(width: 4),
                                            Text(
                                              _formatDate(widget.submission.createdAt),
                                              style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Divider(height: 1),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Icon(LucideIcons.phoneCall, size: 14, color: Color(0xFF10B981)),
                              const SizedBox(width: 6),
                              const Text(
                                'WhatsApp: ',
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textSecondary),
                              ),
                              Text(
                                _fullPhone.isNotEmpty ? _fullPhone : '-',
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                              ),
                              if (_fullPhone.isNotEmpty) ...[
                                const SizedBox(width: 10),
                                InkWell(
                                  onTap: () => _openWhatsApp(_fullPhone),
                                  borderRadius: BorderRadius.circular(6),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF10B981).withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(LucideIcons.messageSquare, size: 12, color: Color(0xFF10B981)),
                                        SizedBox(width: 4),
                                        Text(
                                          'Chat WA',
                                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF10B981)),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Synopsis Section
                    const Text(
                      'Sinopsis / Ringkasan Naskah',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppTheme.borderColor),
                      ),
                      child: _isLoadingDetails
                          ? const Center(
                              child: Padding(
                                padding: EdgeInsets.all(16.0),
                                child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primaryColor),
                              ),
                            )
                          : Text(
                              _fullSynopsis.isNotEmpty
                                  ? _fullSynopsis
                                  : 'Tidak ada sinopsis atau deskripsi yang disertakan pada naskah ini.',
                              style: const TextStyle(
                                fontSize: 13,
                                height: 1.6,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                    ),

                    const SizedBox(height: 20),

                    // Document Attachment Section
                    const Text(
                      'Dokumen / Berkas Naskah',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Builder(
                      builder: (_) {
                        final accentColor = _fullPdfUrl.isNotEmpty
                            ? _getDocumentAccentColor(_fullPdfUrl)
                            : AppTheme.textMuted;
                        final buttonLabel = _getDocumentButtonLabel(_fullPdfUrl);
                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppTheme.inputFillColor,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppTheme.borderColor),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: accentColor.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(LucideIcons.fileText, color: accentColor, size: 22),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _fullPdfUrl.isNotEmpty
                                          ? _getDocumentDisplayTitle(_fullPdfUrl)
                                          : 'Tidak ada berkas naskah terlampir',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _fullPdfUrl.isNotEmpty
                                          ? 'Direct URL Supabase Storage'
                                          : 'Pengirim tidak melampirkan berkas naskah',
                                      style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                                    ),
                                  ],
                                ),
                              ),
                              if (_fullPdfUrl.isNotEmpty)
                                Tooltip(
                                  message: 'Buka / Unduh $buttonLabel',
                                  child: ElevatedButton.icon(
                                    onPressed: () => _openUrl(_fullPdfUrl),
                                    icon: Icon(_getDocumentButtonIcon(_fullPdfUrl), size: 15),
                                    label: Text(buttonLabel),
                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                      textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 16),

            // Footer Status Change Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => Get.back(),
                  child: const Text('Tutup Dialog'),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () {
                        setState(() => _currentStatus = 'pending');
                        widget.onStatusChanged('pending');
                        Get.back();
                      },
                      icon: const Icon(LucideIcons.clock, size: 15, color: Colors.orangeAccent),
                      label: const Text('Pending', style: TextStyle(color: Colors.orangeAccent)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.orangeAccent, width: 1.2),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        setState(() => _currentStatus = 'ditolak');
                        widget.onStatusChanged('ditolak');
                        Get.back();
                      },
                      icon: const Icon(LucideIcons.xCircle, size: 15, color: Colors.redAccent),
                      label: const Text('Tolak Naskah', style: TextStyle(color: Colors.redAccent)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.redAccent, width: 1.2),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() => _currentStatus = 'diterima');
                        widget.onStatusChanged('diterima');
                        Get.back();
                      },
                      icon: const Icon(LucideIcons.checkCircle, size: 15),
                      label: const Text('Terima Naskah'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
