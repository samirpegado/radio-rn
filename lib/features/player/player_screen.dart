import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../audio/radio_player.dart';
import '../../favorites_controller.dart';
import '../../theme/radio_rn_icons.dart';
import '../../widgets/rn_icon.dart';
import '../../widgets/station_logo.dart';

class PlayerScreen extends StatelessWidget {
  const PlayerScreen({super.key, required this.player});

  final RadioPlayer player;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: player,
      builder: (context, _) {
        final station = player.current;
        if (station == null) {
          return const Scaffold(body: Center(child: Text('Nenhuma rádio tocando')));
        }
        return Scaffold(
          appBar: AppBar(
            title: const Text('Ao vivo'),
            actions: [PlayerActions(player: player)],
          ),
          body: PlayerPanel(player: player),
        );
      },
    );
  }
}

class PlayerActions extends StatelessWidget {
  const PlayerActions({super.key, required this.player});

  final RadioPlayer player;

  Future<void> _share() async {
    final station = player.current;
    if (station == null) return;
    final site = station.websiteUrl;
    final text = site == null || site.isEmpty
        ? 'Ouça ${station.name} no Radio RN'
        : 'Ouça ${station.name}: $site';
    await SharePlus.instance.share(ShareParams(text: text));
  }

  @override
  Widget build(BuildContext context) {
    final station = player.current;
    if (station == null) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ValueListenableBuilder(
          valueListenable: FavoritesController.instance,
          builder: (context, favorites, _) {
            final liked = favorites.contains(station.id);
            return IconButton(
              tooltip: liked ? 'Remover dos favoritos' : 'Favoritar',
              onPressed: () => FavoritesController.instance.toggle(station.id),
              icon: RnIcon(
                liked ? RadioRnIcons.heartFilled : RadioRnIcons.heart,
                color: liked ? scheme.tertiary : null,
              ),
            );
          },
        ),
        IconButton(
          tooltip: 'Compartilhar',
          onPressed: _share,
          icon: const RnIcon(RadioRnIcons.share),
        ),
      ],
    );
  }
}

class PlayerPanel extends StatelessWidget {
  const PlayerPanel({super.key, required this.player});

  final RadioPlayer player;

  Future<void> _pickSleepTimer(BuildContext context) async {
    final choice = await showModalBottomSheet<Duration?>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(title: Text('Timer de sono')),
              for (final minutes in [15, 30, 45, 60])
                ListTile(
                  title: Text('$minutes minutos'),
                  onTap: () => Navigator.pop(context, Duration(minutes: minutes)),
                ),
              ListTile(
                title: const Text('Desligar timer'),
                onTap: () => Navigator.pop(context, Duration.zero),
              ),
            ],
          ),
        );
      },
    );
    if (choice == null) return;
    if (choice == Duration.zero) {
      player.cancelSleepTimer();
    } else {
      player.startSleepTimer(choice);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: player,
      builder: (context, _) {
        final station = player.current;
        if (station == null) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Escolha uma rádio para ouvir ao vivo.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        final scheme = Theme.of(context).colorScheme;
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              StationLogo(station: station, size: 160),
              const SizedBox(height: 24),
              Text(
                station.name,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 8),
              Text(station.subtitle, style: TextStyle(color: scheme.onSurfaceVariant)),
              if (player.icyTitle != null) ...[
                const SizedBox(height: 8),
                Text(player.icyTitle!, textAlign: TextAlign.center),
              ],
              if (player.buffering) ...[
                const SizedBox(height: 16),
                const CircularProgressIndicator(),
              ],
              if (player.error != null) ...[
                const SizedBox(height: 16),
                Text(player.error!, style: TextStyle(color: scheme.error)),
                TextButton(
                  onPressed: () =>
                      player.playStation(station, fromQueue: player.stationQueue),
                  child: const Text('Tentar de novo'),
                ),
              ],
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    tooltip: 'Anterior',
                    iconSize: 36,
                    onPressed: player.skipToPrevious,
                    icon: const RnIcon(RadioRnIcons.previous, size: 32),
                  ),
                  IconButton.filled(
                    tooltip: player.playing ? 'Pausar' : 'Tocar',
                    iconSize: 42,
                    onPressed: player.toggle,
                    icon: RnIcon(
                      player.playing ? RadioRnIcons.pause : RadioRnIcons.play,
                      size: 36,
                      color: scheme.onPrimary,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Parar',
                    iconSize: 36,
                    onPressed: player.stop,
                    icon: const RnIcon(RadioRnIcons.stop, size: 32),
                  ),
                  IconButton(
                    tooltip: 'Próxima',
                    iconSize: 36,
                    onPressed: player.skipToNext,
                    icon: const RnIcon(RadioRnIcons.next, size: 32),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const RnIcon(RadioRnIcons.volume),
                  Expanded(
                    child: Slider(
                      value: player.volume,
                      onChanged: player.setVolume,
                    ),
                  ),
                ],
              ),
              TextButton.icon(
                onPressed: () => _pickSleepTimer(context),
                icon: const RnIcon(RadioRnIcons.timer),
                label: Text(
                  player.sleepUntil == null ? 'Timer de sono' : 'Timer ativo',
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }
}
