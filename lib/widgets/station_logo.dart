import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../data/models/station.dart';

class StationLogo extends StatelessWidget {
  const StationLogo({super.key, required this.station, this.size = 48});

  final Station station;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fallback = SvgPicture.asset(
      'assets/brand/symbol.svg',
      width: size,
      height: size,
    );
    final url = station.logoUrl;
    if (url == null || url.isEmpty) {
      return SizedBox(width: size, height: size, child: fallback);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}
