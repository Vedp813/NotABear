// Removed: News tab discontinued (GET /news, /news/{slug}, POST /news/search, /news/image/{slug}). Kept commented for reference.
// import 'package:flutter/material.dart';
// import 'package:flutter_markdown/flutter_markdown.dart';
// import '../../constants/app_theme.dart';
// import '../../services/news_service.dart';
// import '../../main.dart' show RootRouterDelegate;
// import '../../config.dart';
// import 'news_detail.dart';
//
// /// The main widget shown in the nav slot previously called "Backtesting".
// /// It now lists news in a responsive grid and supports opening by slug.
// class NewsScreen extends StatefulWidget {
//   const NewsScreen({super.key});
//
//   @override
//   State<NewsScreen> createState() => _NewsScreenState();
// }
//
// class _NewsScreenState extends State<NewsScreen> {
//   final NewsService _svc = const NewsService();
//   List<Map<String, dynamic>> _items = [];
//   bool _loading = true;
//   final TextEditingController _searchController = TextEditingController();
//   String _query = '';
//
//   @override
//   void initState() {
//     super.initState();
//     _fetch();
//   }
//
//   Future<void> _fetch() async {
//     setState(() => _loading = true);
//     try {
//       final list = await _svc.getNewsList(page: 1, limit: 24);
//       if (!mounted) return;
//       setState(() {
//         _items = list;
//         _loading = false;
//       });
//     } catch (e) {
//       if (!mounted) return;
//       setState(() {
//         _items = [];
//         _loading = false;
//       });
//     }
//   }
//
//   void _openNews(Map<String, dynamic> item) {
//     final slug = (item['slug'] ?? '').toString();
//     if (slug.isEmpty) return;
//     final delegate = Router.of(context).routerDelegate;
//     if (delegate is RootRouterDelegate) {
//       // prefer centralized router if available
//       try {
//         delegate.goToNews(slug);
//         return;
//       } catch (_) {}
//     }
//     Navigator.of(context).push(MaterialPageRoute(builder: (_) => NewsDetailScreen(slug: slug)));
//   }
//
//   @override
//   void dispose() {
//     _searchController.dispose();
//     super.dispose();
//   }
//
//   Widget _buildCard(Map<String, dynamic> item) {
//     final title = item['title'] ?? '';
//     // Debug: Print all keys to see what fields are available
//     print('News item keys: ${item.keys.toList()}');
//     print('image_key value: ${item['image_key']}');
//     print('imageKey value: ${item['imageKey']}');
//     print('image_url value: ${item['image_url']}');
//
//     final imageKey = (item['image_key'] ?? item['imageKey'] ?? '').toString();
//     final img = _resolveNewsImage(imageKey);
//     print('Final image URL: $img');
//     final slug = item['slug'] ?? '';
//     return GestureDetector(
//       onTap: () => _openNews(item),
//       child: Card(
//         color: AppColors.cardBackground,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppBorderRadius.md), side: const BorderSide(color: AppColors.borderColor)),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // fixed-height image area for more consistent grid appearance
//             Container(
//               height: 140,
//               decoration: BoxDecoration(
//                 borderRadius: const BorderRadius.only(topLeft: Radius.circular(6), topRight: Radius.circular(6)),
//                 color: Colors.grey[850],
//               ),
//               child: ClipRRect(
//                 borderRadius: const BorderRadius.only(topLeft: Radius.circular(6), topRight: Radius.circular(6)),
//                 child: img.toString().isNotEmpty
//                     ? Image.network(
//                         img.toString(),
//                         width: double.infinity,
//                         height: 140,
//                         fit: BoxFit.cover,
//                         errorBuilder: (c, e, s) => _placeholderImage(),
//                       )
//                     : _placeholderImage(),
//               ),
//             ),
//             // title overlay area
//             Padding(
//               padding: const EdgeInsets.all(AppSpacing.sm),
//               child: Text(
//                 title.toString(),
//                 maxLines: 2,
//                 overflow: TextOverflow.ellipsis,
//                 style: AppTextStyles.heading3.copyWith(fontSize: 15),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _placeholderImage() {
//     return Container(
//       color: Colors.grey[800],
//       child: const Center(
//         child: Icon(Icons.article, size: 40, color: Colors.white24),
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
//
//   @override
//   Widget build(BuildContext context) {
//     // Filter items by current query.
//     final displayed = _query.trim().isEmpty
//         ? _items
//         : _items.where((it) {
//             final t = (it['title'] ?? '').toString().toLowerCase();
//             return t.contains(_query.toLowerCase());
//           }).toList();
//
//     return Scaffold(
//       backgroundColor: AppColors.blackBackground,
//       body: Padding(
//         padding: const EdgeInsets.all(AppSpacing.md),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Search bar
//             Container(
//               padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
//               child: TextField(
//                 controller: _searchController,
//                 onChanged: (v) => setState(() => _query = v),
//                 style: AppTextStyles.bodyLarge,
//                 decoration: InputDecoration(
//                   hintText: 'Search for news...',
//                   hintStyle: AppTextStyles.bodyMedium,
//                   prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
//                   suffixIcon: _query.isNotEmpty
//                       ? IconButton(
//                           icon: const Icon(Icons.clear, color: AppColors.textSecondary),
//                           onPressed: () {
//                             _searchController.clear();
//                             setState(() => _query = '');
//                           },
//                         )
//                       : null,
//                   filled: true,
//                   fillColor: AppColors.surfaceColor,
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(AppBorderRadius.lg),
//                     borderSide: const BorderSide(color: AppColors.borderColor),
//                   ),
//                   enabledBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(AppBorderRadius.lg),
//                     borderSide: const BorderSide(color: AppColors.borderColor),
//                   ),
//                 ),
//               ),
//             ),
//
//             const SizedBox(height: AppSpacing.sm),
//
//             Expanded(
//               child: _loading
//                   ? const Center(child: CircularProgressIndicator())
//                   : displayed.isEmpty
//                       ? Center(child: Text('No news available', style: AppTextStyles.bodyLarge))
//                       : LayoutBuilder(builder: (context, constraints) {
//                             final width = constraints.maxWidth;
//                             final crossCount = (width / 300).floor().clamp(1, 6);
//                             // compute tile width and choose a comfortable tile height to avoid overflow
//                             final totalSpacing = AppSpacing.md * (crossCount - 1);
//                             final tileWidth = (width - totalSpacing) / crossCount;
//                             const desiredTileHeight = 220.0; // image (140) + title + padding
//                             final childAspectRatio = (tileWidth / desiredTileHeight).clamp(0.6, 3.0);
//
//                             return GridView.builder(
//                               gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                                 crossAxisCount: crossCount,
//                                 mainAxisSpacing: AppSpacing.md,
//                                 crossAxisSpacing: AppSpacing.md,
//                                 childAspectRatio: childAspectRatio,
//                               ),
//                               itemCount: displayed.length,
//                               itemBuilder: (context, idx) => _buildCard(displayed[idx]),
//                             );
//                         }),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// // News detail moved to `news_detail.dart`. Keep the list screen focused here.
