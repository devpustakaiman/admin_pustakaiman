import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/app_toast.dart';
import '../../domain/entities/submission.dart';
import '../controllers/submission_controller.dart';
import '../widgets/submission_review_dialog.dart';

class SubmissionManagementPage extends StatelessWidget {
  const SubmissionManagementPage({super.key});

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

  IconData _getDocumentButtonIcon(String url) {
    if (_isWordDocument(url)) return LucideIcons.download;
    if (_isPdfDocument(url)) return LucideIcons.eye;
    return LucideIcons.externalLink;
  }

  String _getDocumentTooltip(String url) {
    if (_isWordDocument(url)) return 'Buka / Unduh Naskah Word';
    if (_isPdfDocument(url)) return 'Buka Naskah PDF';
    return 'Buka / Unduh File Naskah';
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final year = local.year.toString();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day/$month/$year $hour:$minute';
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

  Widget _buildStatusBadge(
    BuildContext context,
    Submission submission,
    SubmissionController controller,
  ) {
    final color = _getStatusColor(submission.status);
    final statusText = submission.status.toUpperCase();

    return PopupMenuButton<String>(
      tooltip: 'Ubah Status Naskah',
      onSelected: (String newStatus) {
        controller.updateStatus(submission.id, newStatus);
      },
      itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
        const PopupMenuItem<String>(
          value: 'diterima',
          child: Row(
            children: [
              Icon(LucideIcons.checkCircle, color: Color(0xFF10B981), size: 16),
              SizedBox(width: 8),
              Text('DITERIMA'),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'ditolak',
          child: Row(
            children: [
              Icon(LucideIcons.xCircle, color: Colors.redAccent, size: 16),
              SizedBox(width: 8),
              Text('DITOLAK'),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'pending',
          child: Row(
            children: [
              Icon(LucideIcons.clock, color: Colors.orangeAccent, size: 16),
              SizedBox(width: 8),
              Text('PENDING'),
            ],
          ),
        ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              statusText,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            const SizedBox(width: 6),
            Icon(LucideIcons.chevronDown, color: color, size: 14),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SubmissionController>();
    final isMobile = MediaQuery.of(context).size.width < 768;

    Widget buildHeader() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Submission Naskah',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Obx(() {
            final total = controller.filteredSubmissions.length;
            final displayed = controller.paginatedSubmissions.length;
            return Text(
              total == 0
                  ? 'Menampilkan 0 dari 0 naskah terdaftar'
                  : 'Menampilkan $displayed dari $total naskah terdaftar',
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            );
          }),
        ],
      );
    }

    Widget buildActionBar() {
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          // Status Filter Dropdown (Height 44)
          Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.borderColor),
              boxShadow: AppTheme.softShadow,
            ),
            child: Obx(() {
              const statuses = ['Semua Status', 'DITERIMA', 'DITOLAK', 'PENDING'];
              return DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: controller.statusFilter.value,
                  icon: const Icon(LucideIcons.chevronDown, size: 16, color: AppTheme.textSecondary),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      controller.statusFilter.value = newValue;
                    }
                  },
                  items: statuses.map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                ),
              );
            }),
          ),

          // Sort By Dropdown (Height 44)
          Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.borderColor),
              boxShadow: AppTheme.softShadow,
            ),
            child: Obx(() {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(LucideIcons.arrowUpDown, size: 16, color: AppTheme.primaryColor),
                  const SizedBox(width: 8),
                  DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: controller.sortBy.value,
                      icon: const Icon(LucideIcons.chevronDown, size: 16, color: AppTheme.textSecondary),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          controller.sortBy.value = newValue;
                        }
                      },
                      items: const [
                        DropdownMenuItem(value: 'date', child: Text('Urut: Tanggal')),
                        DropdownMenuItem(value: 'name', child: Text('Urut: Nama Penulis')),
                      ],
                    ),
                  ),
                ],
              );
            }),
          ),

          // Asc / Desc Toggle Button (Height 44)
          Obx(() {
            final isAsc = controller.isAscending.value;
            return InkWell(
              onTap: () => controller.isAscending.value = !isAsc,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.borderColor),
                  boxShadow: AppTheme.softShadow,
                ),
                child: Icon(
                  isAsc ? LucideIcons.arrowUp : LucideIcons.arrowDown,
                  size: 18,
                  color: AppTheme.primaryColor,
                ),
              ),
            );
          }),

          // Refresh Button (IconButton, Height 44)
          IconButton(
            onPressed: () => controller.fetchSubmissions(),
            icon: const Icon(LucideIcons.refreshCw, size: 18),
            tooltip: 'Segarkan Data',
            style: IconButton.styleFrom(
              fixedSize: const Size(44, 44),
              backgroundColor: Colors.white,
              side: const BorderSide(color: AppTheme.borderColor),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ],
      );
    }

    Widget buildContentList({required bool isMobileScroll}) {
      return Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppTheme.primaryColor),
          );
        }

        if (controller.errorMessage.value.isNotEmpty) {
          return Center(
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.redAccent.withValues(alpha: 0.3)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(LucideIcons.alertCircle, color: Colors.redAccent, size: 40),
                  const SizedBox(height: 12),
                  Text(
                    'Terjadi Kesalahan:\n${controller.errorMessage.value}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => controller.fetchSubmissions(),
                    icon: const Icon(LucideIcons.refreshCw, size: 16),
                    label: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        final displaySubmissions = controller.paginatedSubmissions;

        if (displaySubmissions.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha: 0.08),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      LucideIcons.inbox,
                      size: 48,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Belum ada data submission naskah masuk.',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: isMobileScroll,
          physics: isMobileScroll ? const NeverScrollableScrollPhysics() : null,
          itemCount: displaySubmissions.length,
          itemBuilder: (context, index) {
            final submission = displaySubmissions[index];

            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.borderColor),
                boxShadow: AppTheme.softShadow,
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (submission.title.isNotEmpty || submission.genre.isNotEmpty) ...[
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (submission.title.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryColor.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Judul Naskah: ${submission.title}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primaryColor,
                                ),
                              ),
                            ),
                          if (submission.genre.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.indigo.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Colors.indigo.withValues(alpha: 0.2),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(LucideIcons.tag, size: 12, color: Colors.indigo),
                                  const SizedBox(width: 5),
                                  Text(
                                    submission.genre,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.indigo,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                    ],

                    if (isMobile) ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const CircleAvatar(
                            radius: 20,
                            backgroundColor: AppTheme.inputFillColor,
                            child: Icon(LucideIcons.user, size: 20, color: AppTheme.primaryColor),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  submission.senderName,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                _buildStatusBadge(context, submission, controller),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(LucideIcons.mail, size: 13, color: AppTheme.textSecondary),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  submission.email,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textSecondary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          if (submission.phone.isNotEmpty)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(LucideIcons.phoneCall, size: 13, color: Color(0xFF10B981)),
                                const SizedBox(width: 4),
                                Text(
                                  submission.phone,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(LucideIcons.clock, size: 13, color: AppTheme.textMuted),
                              const SizedBox(width: 4),
                              Text(
                                _formatDate(submission.createdAt),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ] else
                      Row(
                        children: [
                          const CircleAvatar(
                            radius: 20,
                            backgroundColor: AppTheme.inputFillColor,
                            child: Icon(LucideIcons.user, size: 20, color: AppTheme.primaryColor),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  submission.senderName,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Wrap(
                                  spacing: 12,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(LucideIcons.mail, size: 13, color: AppTheme.textSecondary),
                                        const SizedBox(width: 4),
                                        Text(
                                          submission.email,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppTheme.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (submission.phone.isNotEmpty)
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(LucideIcons.phoneCall, size: 13, color: Color(0xFF10B981)),
                                          const SizedBox(width: 4),
                                          Text(
                                            submission.phone,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: AppTheme.textPrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(LucideIcons.clock, size: 13, color: AppTheme.textMuted),
                                        const SizedBox(width: 4),
                                        Text(
                                          _formatDate(submission.createdAt),
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppTheme.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          _buildStatusBadge(context, submission, controller),
                        ],
                      ),

                    if (submission.synopsis.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppTheme.inputFillColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          submission.synopsis,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.textPrimary,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 16),

                    Wrap(
                      alignment: WrapAlignment.end,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () {
                            Get.dialog(
                              SubmissionReviewDialog(
                                submission: submission,
                                onStatusChanged: (newStatus) {
                                  controller.updateStatus(submission.id, newStatus);
                                },
                              ),
                            );
                          },
                          icon: const Icon(LucideIcons.fileText, size: 16),
                          label: const Text('Review Detail'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            foregroundColor: Colors.white,
                          ),
                        ),
                        if (submission.pdfDocumentUrl.isNotEmpty)
                          Tooltip(
                            message: _getDocumentTooltip(submission.pdfDocumentUrl),
                            child: OutlinedButton.icon(
                              onPressed: () => controller.previewPdf(
                                submission.pdfDocumentUrl,
                              ),
                              icon: Icon(
                                _getDocumentButtonIcon(submission.pdfDocumentUrl),
                                size: 16,
                              ),
                              label: Text(
                                _getDocumentButtonLabel(submission.pdfDocumentUrl),
                              ),
                            ),
                          ),
                        IconButton(
                          icon: const Icon(LucideIcons.trash2, size: 18, color: Colors.redAccent),
                          tooltip: 'Hapus Submission',
                          onPressed: () => _confirmDelete(context, controller, submission),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.redAccent.withValues(alpha: 0.1),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      });
    }

    Widget buildPaginationFooter() {
      return Obx(() {
        final total = controller.filteredSubmissions.length;
        final page = controller.currentPage.value;
        final pageSize = controller.pageSize;
        final start = total == 0 ? 0 : (page * pageSize) + 1;
        final end = ((page + 1) * pageSize).clamp(0, total);
        final hasPrev = page > 0;
        final hasNext = (page + 1) * pageSize < total;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          margin: const EdgeInsets.only(top: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.borderColor),
            boxShadow: AppTheme.softShadow,
          ),
          child: isMobile
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      total > 0
                          ? 'Menampilkan $start - $end dari $total naskah'
                          : 'Menampilkan 0 dari 0',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          onPressed: hasPrev ? controller.prevPage : null,
                          icon: const Icon(LucideIcons.chevronLeft, size: 16),
                          tooltip: 'Sebelumnya',
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            'Halaman ${page + 1}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: hasNext ? controller.nextPage : null,
                          icon: const Icon(LucideIcons.chevronRight, size: 16),
                          tooltip: 'Selanjutnya',
                        ),
                      ],
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      total > 0
                          ? 'Menampilkan $start - $end dari $total naskah (Halaman ${page + 1})'
                          : 'Menampilkan 0 dari 0',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: hasPrev ? controller.prevPage : null,
                          icon: const Icon(LucideIcons.chevronLeft, size: 14),
                          label: const Text('Sebelumnya'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            textStyle: const TextStyle(fontSize: 12),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'Halaman ${page + 1}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: hasNext ? controller.nextPage : null,
                          icon: const Icon(LucideIcons.chevronRight, size: 14),
                          label: const Text('Selanjutnya'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            textStyle: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
        );
      });
    }

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: isMobile
          ? SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildHeader(),
                  const SizedBox(height: 20),
                  buildActionBar(),
                  const SizedBox(height: 24),
                  buildContentList(isMobileScroll: true),
                  const SizedBox(height: 16),
                  buildPaginationFooter(),
                ],
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(28.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildHeader(),
                  const SizedBox(height: 20),
                  buildActionBar(),
                  const SizedBox(height: 24),
                  Expanded(
                    child: buildContentList(isMobileScroll: false),
                  ),
                  const SizedBox(height: 10),
                  buildPaginationFooter(),
                ],
              ),
            ),
    );
  }

  void _confirmDelete(BuildContext context, SubmissionController controller, Submission submission) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Submission', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text('Apakah Anda yakin ingin memindahkan submission naskah dari "${submission.senderName}" ke Keranjang Sampah?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Batal', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await controller.deleteSubmission(submission.id);
              if (context.mounted) {
                AppToast.showSuccess(context, 'Submission dari "${submission.senderName}" dipindahkan ke Keranjang Sampah.');
              }
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}
