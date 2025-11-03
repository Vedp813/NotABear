import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../constants/app_theme.dart';
import 'url_launcher.dart';


class ShareDialog extends StatelessWidget {
  final String shareUrl;
  final String? title;
  const ShareDialog({Key? key, required this.shareUrl, this.title}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.cardBackground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: 320,
          maxWidth: 380,
          minHeight: 220,
          maxHeight: 340,
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 4),
                  Center(
                    child: Text(
                      'Share',
                      style: AppTextStyles.heading2.copyWith(fontSize: 18),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            shareUrl,
                            style: const TextStyle(color: Colors.white, fontSize: 14),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.copy, color: Colors.white),
                          tooltip: 'Copy link',
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: shareUrl));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: const Text('Link copied!')),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 24,
                    runSpacing: 18,
                    children: [
                      _SocialIconWithText(
                        assetPath: 'assets/Whatsapp.svg',
                        color: Color(0xFF25D366),
                        label: 'WhatsApp',
                        iconSize: 32,
                        textSize: 12,
                        onTap: () => _shareTo(context, 'WhatsApp', shareUrl),
                      ),
                      _SocialIconWithText(
                        assetPath: 'assets/facebook.svg',
                        color: Color(0xFF4267B2),
                        label: 'Facebook',
                        iconSize: 32,
                        textSize: 12,
                        onTap: () => _shareTo(context, 'Facebook', shareUrl),
                      ),
                      _SocialIconWithText(
                        assetPath: 'assets/twitter.svg',
                        color: Color(0xFF1DA1F2),
                        label: 'Twitter',
                        iconSize: 32,
                        textSize: 12,
                        onTap: () => _shareTo(context, 'Twitter', shareUrl),
                      ),
                      _SocialIconWithText(
                        assetPath: 'assets/email.svg',
                        color: Colors.redAccent,
                        label: 'Email',
                        iconSize: 32,
                        textSize: 12,
                        onTap: () => _shareTo(context, 'Email', shareUrl),
                      ),
                      _SocialIconWithText(
                        assetPath: 'assets/Telegram.svg',
                        color: Color(0xFF0088cc),
                        label: 'Telegram',
                        iconSize: 32,
                        textSize: 12,
                        onTap: () => _shareTo(context, 'Telegram', shareUrl),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 24),
                onPressed: () => Navigator.pop(context),
                tooltip: 'Close',
                padding: EdgeInsets.zero,
                constraints: BoxConstraints(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _shareTo(BuildContext context, String platform, String url) {
    final String shareText = title != null ? '$title - $url' : url;
    final String encodedUrl = Uri.encodeComponent(url);
    final String encodedText = Uri.encodeComponent(shareText);
    String shareUrl;
    
    switch (platform) {
      case 'WhatsApp':
        shareUrl = 'https://wa.me/?text=$encodedText';
        break;
      case 'Facebook':
        shareUrl = 'https://www.facebook.com/sharer/sharer.php?u=$encodedUrl';
        break;
      case 'Twitter':
        shareUrl = 'https://twitter.com/intent/tweet?url=$encodedUrl&text=${title != null ? Uri.encodeComponent(title!) : ""}';
        break;
      case 'Email':
        final subject = Uri.encodeComponent(title ?? 'Check out this trade idea');
        shareUrl = 'mailto:?subject=$subject&body=$encodedText';
        break;
      case 'Telegram':
        shareUrl = 'https://t.me/share/url?url=$encodedUrl&text=${title != null ? Uri.encodeComponent(title!) : ""}';
        break;
      default:
        // Fallback - just copy to clipboard
        Clipboard.setData(ClipboardData(text: url));
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: const Text('Link copied to clipboard')),
          );
        return;
    }
    
    // Launch URL and close dialog
    launchUrl(shareUrl);
    Navigator.pop(context);
  }
}



class _SocialIconWithText extends StatelessWidget {
  final String assetPath;
  final Color color;
  final String label;
  final double iconSize;
  final double textSize;
  final VoidCallback onTap;

  const _SocialIconWithText({
    required this.assetPath,
    required this.color,
    required this.label,
    required this.iconSize,
    required this.textSize,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.13),
              borderRadius: BorderRadius.circular(20),
            ),
            child: SvgPicture.asset(
              assetPath,
              width: iconSize,
              height: iconSize,
              fit: BoxFit.contain,
            ),
          ),
        ),
        SizedBox(height: 3),
        Text(
          label,
          style: TextStyle(fontSize: textSize, fontWeight: FontWeight.w500, color: Colors.white),
        ),
      ],
    );
  }
}
