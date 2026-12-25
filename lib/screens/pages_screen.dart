import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

import '../l10n/app_localizations.dart';
import '../theme/pdf_free_icons.dart';

class PagesScreen extends StatelessWidget {
  const PagesScreen({
    super.key,
    required this.document,
    required this.currentPage,
    required this.onOpenPage,
    required this.onRotate,
    required this.onDelete,
  });

  final PdfDocument document;
  final int currentPage;
  final ValueChanged<int> onOpenPage;
  final ValueChanged<int> onRotate;
  final ValueChanged<int> onDelete;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(t.pages)),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.72,
        ),
        itemCount: document.pages.length,
        itemBuilder: (context, index) {
          final pageNumber = index + 1;
          final selected = pageNumber == currentPage;
          return Material(
            color: Theme.of(context).colorScheme.surfaceContainer,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                onOpenPage(pageNumber);
                Navigator.of(context).pop();
              },
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  children: [
                    Expanded(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: selected
                                ? Theme.of(context).colorScheme.primary
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: PdfPageView(
                          document: document,
                          pageNumber: pageNumber,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text('$pageNumber'),
                        const Spacer(),
                        IconButton(
                          tooltip: t.rotatePage,
                          onPressed: () => onRotate(pageNumber),
                          icon: const PdfFreeIcon(PdfFreeIcons.rotate, size: 20),
                        ),
                        IconButton(
                          tooltip: t.deletePage,
                          onPressed: () => onDelete(pageNumber),
                          icon: const PdfFreeIcon(PdfFreeIcons.deletePage, size: 20),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
