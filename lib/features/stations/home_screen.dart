import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../audio/radio_player.dart';
import '../../data/catalog_repository.dart';
import '../../data/models/station.dart';
import '../../favorites_controller.dart';
import '../../screens/donation_screen.dart';
import '../../screens/privacy_screen.dart';
import '../../theme/radio_rn_icons.dart';
import '../../widgets/rn_icon.dart';
import '../../widgets/station_logo.dart';
import '../player/mini_player.dart';
import '../player/player_screen.dart';

enum _CatalogFilter { all, favorites, city }

const _wideLayoutMinWidth = 900.0;

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.catalog,
    required this.player,
  });

  final CatalogRepository catalog;
  final RadioPlayer player;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();
  _CatalogFilter _filter = _CatalogFilter.all;
  String? _city;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Station> _visibleStations() {
    final query = _search.text.trim().toLowerCase();
    final favorites = FavoritesController.instance.value;
    return widget.catalog.stations.where((station) {
      if (_filter == _CatalogFilter.favorites && !favorites.contains(station.id)) {
        return false;
      }
      if (_filter == _CatalogFilter.city && _city != null && station.city != _city) {
        return false;
      }
      if (query.isEmpty) return true;
      return station.name.toLowerCase().contains(query) ||
          station.city.toLowerCase().contains(query) ||
          (station.frequency ?? '').toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _pickCity() async {
    final cities = widget.catalog.cities;
    final selected = await showModalBottomSheet<String>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: ListView(
            children: [
              const ListTile(title: Text('Cidades')),
              for (final city in cities)
                ListTile(
                  title: Text(city),
                  trailing: city == _city ? const Icon(Icons.check) : null,
                  onTap: () => Navigator.pop(context, city),
                ),
            ],
          ),
        );
      },
    );
    if (selected == null) return;
    setState(() {
      _filter = _CatalogFilter.city;
      _city = selected;
    });
  }

  Future<void> _play(Station station) async {
    try {
      await widget.player.playStation(station, fromQueue: _visibleStations());
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível tocar ${station.name}.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedBuilder(
      animation: Listenable.merge([
        widget.catalog,
        widget.player,
        FavoritesController.instance,
      ]),
      builder: (context, _) {
        final stations = _visibleStations();
        final wide = MediaQuery.sizeOf(context).width >= _wideLayoutMinWidth;
        final catalogPane = Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Buscar rádio',
                  prefixIcon: const Padding(
                    padding: EdgeInsets.all(12),
                    child: RnIcon(RadioRnIcons.search),
                  ),
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Wrap(
                spacing: 8,
                children: [
                  FilterChip(
                    label: const Text('Todas'),
                    selected: _filter == _CatalogFilter.all,
                    onSelected: (_) => setState(() {
                      _filter = _CatalogFilter.all;
                      _city = null;
                    }),
                  ),
                  FilterChip(
                    avatar: const RnIcon(RadioRnIcons.heart, size: 18),
                    label: const Text('Favoritos'),
                    selected: _filter == _CatalogFilter.favorites,
                    onSelected: (_) => setState(() {
                      _filter = _CatalogFilter.favorites;
                      _city = null;
                    }),
                  ),
                  FilterChip(
                    avatar: const RnIcon(RadioRnIcons.city, size: 18),
                    label: Text(_city ?? 'Cidades'),
                    selected: _filter == _CatalogFilter.city,
                    onSelected: (_) => _pickCity(),
                  ),
                ],
              ),
            ),
            if (widget.catalog.syncing) const LinearProgressIndicator(minHeight: 2),
            Expanded(child: _buildBody(stations)),
            if (!wide) MiniPlayer(player: widget.player),
          ],
        );
        return Scaffold(
          appBar: AppBar(
            titleSpacing: 16,
            title: Row(
              children: [
                SvgPicture.asset(
                  isDark ? 'assets/brand/logo_dark.svg' : 'assets/brand/logo_light.svg',
                  height: 32,
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Privacidade',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const PrivacyScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.privacy_tip_outlined),
              ),
              IconButton(
                tooltip: 'Doação',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const DonationScreen(),
                    ),
                  );
                },
                icon: const RnIcon(RadioRnIcons.donate),
              ),
            ],
          ),
          body: wide
              ? Row(
                  children: [
                    Expanded(flex: 5, child: catalogPane),
                    const VerticalDivider(width: 1),
                    Expanded(
                      flex: 4,
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
                            child: Row(
                              children: [
                                Text(
                                  'Ao vivo',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                const Spacer(),
                                PlayerActions(player: widget.player),
                              ],
                            ),
                          ),
                          Expanded(child: PlayerPanel(player: widget.player)),
                        ],
                      ),
                    ),
                  ],
                )
              : catalogPane,
        );
      },
    );
  }

  Widget _buildBody(List<Station> stations) {
    if (widget.catalog.loading && widget.catalog.stations.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (widget.catalog.error != null && widget.catalog.stations.isEmpty) {
      return _EmptyState(
        message: widget.catalog.error!,
        actionLabel: 'Tentar de novo',
        onAction: widget.catalog.sync,
      );
    }
    if (stations.isEmpty) {
      return _EmptyState(
        message: _filter == _CatalogFilter.favorites
            ? 'Nenhuma rádio favorita ainda.'
            : 'Nenhuma rádio encontrada.',
      );
    }
    return RefreshIndicator(
      onRefresh: widget.catalog.sync,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
        itemCount: stations.length,
        separatorBuilder: (_, _) => const SizedBox(height: 4),
        itemBuilder: (context, index) {
          final station = stations[index];
          final liked = FavoritesController.instance.contains(station.id);
          final playing = widget.player.current?.id == station.id;
          return ListTile(
            leading: StationLogo(station: station),
            title: Text(station.name),
            subtitle: Text(station.subtitle),
            selected: playing,
            onTap: () => _play(station),
            trailing: IconButton(
              tooltip: liked ? 'Remover dos favoritos' : 'Favoritar',
              onPressed: () => FavoritesController.instance.toggle(station.id),
              icon: RnIcon(
                liked ? RadioRnIcons.heartFilled : RadioRnIcons.heart,
                color: liked ? Theme.of(context).colorScheme.tertiary : null,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const RnIcon(RadioRnIcons.radio, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
