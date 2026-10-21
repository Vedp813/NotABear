// Removed: News tab discontinued (GET /news, /news/{slug}, POST /news/search, /news/image/{slug}). Kept commented for reference.
// import 'package:flutter/material.dart';
// import 'package:flutter_markdown/flutter_markdown.dart';
// import '../../constants/app_theme.dart';
// import '../../config.dart';
// import '../../services/news_service.dart';
//
// class NewsDetailScreen extends StatefulWidget {
//   final String slug;
//   const NewsDetailScreen({super.key, required this.slug});
//
//   @override
//   State<NewsDetailScreen> createState() => _NewsDetailScreenState();
// }
//
// class _NewsDetailScreenState extends State<NewsDetailScreen> {
//   final NewsService _svc = const NewsService();
//   Map<String, dynamic>? _article;
//   bool _loading = true;
//
//   @override
//   void initState() {
//     super.initState();
//     _load();
//   }
//
//   Future<void> _load() async {
//     setState(() => _loading = true);
//     try {
//       final a = await _svc.getNewsBySlug(widget.slug);
//       if (!mounted) return;
//       setState(() {
//         _article = a;
//         _loading = false;
//       });
//     } catch (e) {
//       if (!mounted) return;
//       setState(() {
//         _article = null;
//         _loading = false;
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final isMobile = MediaQuery.of(context).size.width < 800;
//
//     return Scaffold(
//       backgroundColor: AppColors.blackBackground,
//       appBar: AppBar(
//         backgroundColor: AppColors.cardBackground,
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back),
//           onPressed: () {
//             final delegate = Router.of(context).routerDelegate;
//             try {
//               (delegate as dynamic).goNews();
//               return;
//             } catch (_) {}
//             Navigator.of(context).pop();
//           },
//         ),
//         title: SelectableText(_article?['title']?.toString() ?? 'News', style: AppTextStyles.heading2.copyWith(fontSize: 18), toolbarOptions: const ToolbarOptions(copy: true, selectAll: true)),
//       ),
//       body: _loading
//           ? const Center(child: CircularProgressIndicator())
//           : _article == null
//               ? Center(child: SelectableText('Failed to load article', style: AppTextStyles.bodyLarge, toolbarOptions: const ToolbarOptions(copy: true, selectAll: true)))
//               : LayoutBuilder(builder: (context, constraints) {
//                   final media = MediaQuery.of(context);
//                   final double availableHeight = media.size.height -
//                       kToolbarHeight -
//                       media.padding.top -
//                       (AppSpacing.md * 2);
//
//                   if (isMobile) {
//                     return SingleChildScrollView(
//                       padding: const EdgeInsets.all(AppSpacing.md),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           ClipRRect(
//                             borderRadius: BorderRadius.circular(8),
//                             child: AspectRatio(aspectRatio: 16 / 9, child: _buildHeader()),
//                           ),
//                           const SizedBox(height: 8),
//                           _buildDateBlock(),
//                           const SizedBox(height: 8),
//                           _buildContent(),
//                         ],
//                       ),
//                     );
//                   }
//
//                   return Padding(
//                     padding: const EdgeInsets.all(AppSpacing.md),
//                     child: SizedBox(
//                       height: availableHeight,
//                       child: Row(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Expanded(
//                             flex: 4,
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 ClipRRect(
//                                   borderRadius: BorderRadius.circular(8),
//                                   child: AspectRatio(aspectRatio: 16 / 9, child: _buildHeader()),
//                                 ),
//                                 const SizedBox(height: 8),
//                                 _buildDateBlock(),
//                               ],
//                             ),
//                           ),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             flex: 6,
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 const SizedBox(height: 4),
//                                 Expanded(
//                                   child: Container(
//                                     padding: const EdgeInsets.all(AppSpacing.md),
//                                     decoration: BoxDecoration(
//                                       color: Theme.of(context).cardColor,
//                                       borderRadius: BorderRadius.circular(8),
//                                     ),
//                                     child: SingleChildScrollView(child: _buildContent()),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 }),
//     );
//   }
//
//   Widget _buildTitleBlock() {
//     final title = _article?['title'] ?? '';
//       return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//         SelectableText(title.toString(), style: AppTextStyles.heading1.copyWith(fontSize: 22), toolbarOptions: const ToolbarOptions(copy: true, selectAll: true)),
//       ]);
//   }
//
//   Widget _buildHeader() {
//     final imageKey = (_article?['image_key'] ?? '').toString();
//     final img = _resolveNewsImage(imageKey);
//     if (img.isEmpty) {
//       return Container(
//         color: Colors.grey[850],
//         child: const Center(child: Icon(Icons.broken_image, color: Colors.white24, size: 48)),
//       );
//     }
//
//     return Image.network(
//       img,
//       width: double.infinity,
//       fit: BoxFit.cover,
//       errorBuilder: (c, e, s) => Container(
//         color: Colors.grey[850],
//         child: const Center(child: Icon(Icons.broken_image, color: Colors.white24, size: 48)),
//       ),
//     );
//   }
//
//   String _resolveNewsImage(String imageKey) {
//     if (imageKey.isEmpty) return '';
//     // If it's already a full URL, return as-is
//     if (imageKey.startsWith('http')) return imageKey;
//     // Otherwise, treat it as an image_key and construct the API URL
//     return '$baseUrl/api/v1/news/image/$imageKey';
//   }
//
//     Widget _buildDateBlock() {
//         final created = _article?['created_at'] ?? '';
//         final display = _formatDate(created.toString());
//         return Padding(
//           padding: const EdgeInsets.only(top: AppSpacing.sm),
//           child: SelectableText(display, style: AppTextStyles.bodySmall, toolbarOptions: const ToolbarOptions(copy: true, selectAll: true)),
//         );
//     }
//
//     String _formatDate(String raw) {
//       if (raw.isEmpty) return '';
//       try {
//         final dt = DateTime.tryParse(raw);
//         if (dt == null) return raw;
//         // convert to local time and format: 'Jan 22, 2026 • 3:04 PM'
//         final local = dt.toLocal();
//         const months = [
//           'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
//         ];
//         final month = months[local.month - 1];
//         final day = local.day;
//         final year = local.year;
//         var hour = local.hour;
//         final minute = local.minute.toString().padLeft(2, '0');
//         final ampm = hour >= 12 ? 'PM' : 'AM';
//         hour = hour % 12 == 0 ? 12 : hour % 12;
//         return '$month $day, $year • $hour:$minute $ampm';
//       } catch (_) {
//         return raw;
//       }
//     }
//
//     Widget _buildExcerpt() {
//       final raw = _article?['article_content'] ?? '';
//       final text = raw.toString();
//       if (text.isEmpty) return const SizedBox.shrink();
//       final excerpt = text.length > 400 ? '${text.substring(0, 400)}...' : text;
//       return Padding(
//         padding: const EdgeInsets.only(top: AppSpacing.sm),
//         child: SelectableText(excerpt, style: AppTextStyles.bodyMedium, toolbarOptions: const ToolbarOptions(copy: true, selectAll: true)),
//       );
//     }
//
//   Widget _buildContent() {
//     final raw = _article?['article_content'] ?? '';
//     return Container(
//       padding: const EdgeInsets.all(AppSpacing.md),
//       decoration: BoxDecoration(color: AppColors.cardBackground, borderRadius: BorderRadius.circular(AppBorderRadius.md), border: Border.all(color: AppColors.borderColor)),
//       child: MarkdownBody(
//         data: raw.toString(),
//         selectable: true,
//         styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(p: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70)),
//       ),
//     );
//   }
// }
