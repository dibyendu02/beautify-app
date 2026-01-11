import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/language_service.dart';
import '../../l10n/app_localizations.dart';

class LanguageSelector extends ConsumerWidget {
  final bool showTitle;
  final bool showFlags;

  const LanguageSelector({
    super.key,
    this.showTitle = true,
    this.showFlags = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLocale = ref.watch(languageProvider);
    final l10n = AppLocalizations.of(context)!;
    final supportedLanguages = LanguageService.getSupportedLanguages();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showTitle) ...[
          Text(
            l10n.language,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
        ],
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: supportedLanguages.map((language) {
              final isSelected = currentLocale.languageCode == language['code'];
              final isFirst = supportedLanguages.first == language;
              final isLast = supportedLanguages.last == language;

              return Container(
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF8B5FBF).withValues(alpha: 0.1) : null,
                  borderRadius: BorderRadius.only(
                    topLeft: isFirst ? const Radius.circular(8) : Radius.zero,
                    topRight: isFirst ? const Radius.circular(8) : Radius.zero,
                    bottomLeft: isLast ? const Radius.circular(8) : Radius.zero,
                    bottomRight: isLast ? const Radius.circular(8) : Radius.zero,
                  ),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: showFlags ? _buildFlag(language['code']!) : null,
                  title: Text(
                    language['nativeName']!,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      color: isSelected ? const Color(0xFF8B5FBF) : Colors.black87,
                    ),
                  ),
                  subtitle: Text(
                    language['name']!,
                    style: TextStyle(
                      fontSize: 14,
                      color: isSelected 
                          ? const Color(0xFF8B5FBF).withValues(alpha: 0.7)
                          : Colors.grey[600],
                    ),
                  ),
                  trailing: isSelected 
                      ? const Icon(
                          Icons.check_circle,
                          color: Color(0xFF8B5FBF),
                          size: 24,
                        )
                      : null,
                  onTap: () {
                    if (!isSelected) {
                      ref.read(languageProvider.notifier).changeLanguage(language['code']!);
                      
                      // Show feedback
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            l10n.language == 'Language' 
                                ? 'Language changed to ${language['nativeName']}'
                                : 'Keel muudetud: ${language['nativeName']}',
                          ),
                          duration: const Duration(seconds: 2),
                          backgroundColor: const Color(0xFF8B5FBF),
                        ),
                      );
                    }
                  },
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildFlag(String languageCode) {
    String flagEmoji;
    switch (languageCode) {
      case 'et':
        flagEmoji = '🇪🇪';
        break;
      case 'en':
      default:
        flagEmoji = '🇬🇧';
        break;
    }

    return Container(
      width: 32,
      height: 24,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.grey[300]!, width: 0.5),
      ),
      child: Center(
        child: Text(
          flagEmoji,
          style: const TextStyle(fontSize: 16),
        ),
      ),
    );
  }
}

// Compact language switcher for app bars
class LanguageSwitcher extends ConsumerWidget {
  const LanguageSwitcher({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLocale = ref.watch(languageProvider);
    
    return PopupMenuButton<String>(
      icon: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            currentLocale.languageCode.toUpperCase(),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF8B5FBF),
            ),
          ),
          const SizedBox(width: 4),
          const Icon(
            Icons.language,
            size: 20,
            color: Color(0xFF8B5FBF),
          ),
        ],
      ),
      onSelected: (String languageCode) {
        ref.read(languageProvider.notifier).changeLanguage(languageCode);
      },
      itemBuilder: (BuildContext context) {
        final supportedLanguages = LanguageService.getSupportedLanguages();
        
        return supportedLanguages.map((language) {
          final isSelected = currentLocale.languageCode == language['code'];
          
          return PopupMenuItem<String>(
            value: language['code'],
            child: Row(
              children: [
                Text(
                  language['code'] == 'et' ? '🇪🇪' : '🇬🇧',
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(width: 12),
                Text(
                  language['nativeName']!,
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    color: isSelected ? const Color(0xFF8B5FBF) : null,
                  ),
                ),
                if (isSelected) ...[
                  const Spacer(),
                  const Icon(
                    Icons.check,
                    size: 16,
                    color: Color(0xFF8B5FBF),
                  ),
                ],
              ],
            ),
          );
        }).toList();
      },
    );
  }
}