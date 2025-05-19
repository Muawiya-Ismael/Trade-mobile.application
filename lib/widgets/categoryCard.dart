import 'package:flutter/material.dart';
import 'package:trade_app/pages/trades_page.dart';

import '../services/firebase_service.dart';

class CategoryCard extends StatelessWidget {
  final String title;
  final String bgImage;
  final String href;

  const CategoryCard({
    super.key,
    required this.title,
    required this.bgImage,
    required this.href,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SizedBox(
      width: 120,
      height: 140,
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => TradesPage(tradeRepository: FirebaseTradeService(), categoryId: href),
            ),
          );
        },
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              bgImage.isNotEmpty
                  ? Image.network(
                bgImage,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    _FallbackContent(colorScheme: colorScheme),
              )
                  : _FallbackContent(colorScheme: colorScheme),

              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.3),
                    ],
                  ),
                ),
              ),

              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                  color: colorScheme.primary.withOpacity(0.8),
                  child: Text(
                    title,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FallbackContent extends StatelessWidget {
  final ColorScheme colorScheme;

  const _FallbackContent({required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: colorScheme.surfaceVariant,
      alignment: Alignment.center,
      child: const Icon(Icons.category, size: 40),
    );
  }
}
