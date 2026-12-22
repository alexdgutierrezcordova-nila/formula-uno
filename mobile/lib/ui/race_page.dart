import 'package:material_ui/material_ui.dart';

import '../domain/catalog.dart';
import '../domain/lap_simulation.dart';
import '../domain/models.dart';
import 'theme.dart';

class RacePage extends StatefulWidget {
  const RacePage({
    super.key,
    required this.track,
    required this.onTrackChanged,
    required this.onLapFinished,
    required this.carBuilder,
  });

  final Track track;
  final ValueChanged<Track> onTrackChanged;

  /// Guarda la vuelta. Termina cuando ya está en SQLite.
  final Future<void> Function(Pilot pilot, Track track, int lapMs)
  onLapFinished;
  final Widget Function(bool running) carBuilder;

  @override
  State<RacePage> createState() => _RacePageState();
}

class _RacePageState extends State<RacePage>
    with SingleTickerProviderStateMixin {
  late final _progress = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );
  Pilot _pilot = pilots.first;
  LapSimulation? _lap;
  bool _running = false;
  String? _message;

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    // Se fijan al salir, por si cambian mientras corre la vuelta.
    final (pilot, track) = (_pilot, widget.track);
    final lap = LapSimulation(track);
    setState(() {
      _lap = lap;
      _running = true;
      _message = null;
    });
    String message;
    try {
      await _progress.forward(from: 0).orCancel;
      await widget.onLapFinished(pilot, track, lap.lapMs);
      message = 'Vuelta guardada en el celular';
    } on TickerCanceled {
      return; // Se cerró la pantalla a mitad de la vuelta.
    } catch (_) {
      message = 'No se pudo guardar la vuelta';
    }
    if (!mounted) return;
    setState(() {
      _running = false;
      _message = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(child: widget.carBuilder(_running)),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AnimatedBuilder(
                animation: _progress,
                builder: (_, _) => _Telemetry(_lap, _progress.value, _running),
              ),
              SizedBox(
                height: 32,
                child: Center(
                  child: Text(
                    _message ?? '',
                    style: const TextStyle(color: amber),
                  ),
                ),
              ),
              DropdownMenu<Pilot>(
                label: const Text('Piloto'),
                expandedInsets: EdgeInsets.zero,
                enabled: !_running,
                initialSelection: _pilot,
                requestFocusOnTap: false,
                menuHeight: 320,
                onSelected: (pilot) {
                  if (pilot != null) setState(() => _pilot = pilot);
                },
                dropdownMenuEntries: [
                  for (final pilot in pilots)
                    DropdownMenuEntry(value: pilot, label: pilot.name),
                ],
              ),
              const SizedBox(height: 12),
              TrackPicker(
                selected: widget.track,
                onChanged: _running ? null : widget.onTrackChanged,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _running ? null : _start,
                icon: const Icon(Icons.sports_score),
                label: Text(_running ? 'En pista' : 'Iniciar vuelta'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  textStyle: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class TrackPicker extends StatelessWidget {
  const TrackPicker({super.key, required this.selected, this.onChanged});
  final Track selected;
  final ValueChanged<Track>? onChanged;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    return SegmentedButton<Track>(
      showSelectedIcon: false,
      segments: [
        for (final track in tracks)
          ButtonSegment(value: track, label: Text(track.name)),
      ],
      selected: {selected},
      onSelectionChanged: onChanged == null
          ? null
          : (selection) => onChanged(selection.first),
    );
  }
}

class _Telemetry extends StatelessWidget {
  const _Telemetry(this.lap, this.progress, this.running);
  final LapSimulation? lap;
  final double progress;
  final bool running;

  @override
  Widget build(BuildContext context) {
    final lap = this.lap;
    final live = running && lap != null;
    return Column(
      children: [
        Text(
          formatLap(lap?.elapsedMs(progress) ?? 0),
          style: const TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.w700,
            fontFeatures: tabular,
          ),
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(value: running ? progress : 0),
        const SizedBox(height: 8),
        Row(
          children: [
            _Reading(
              'Velocidad',
              live ? '${lap.speedKmh(progress)} km/h' : '–',
            ),
            _Reading('Marcha', live ? '${lap.gear(progress)}' : '–'),
            _Reading('Sector', live ? '${lap.sector(progress)} de 3' : '–'),
          ],
        ),
      ],
    );
  }
}

class _Reading extends StatelessWidget {
  const _Reading(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            fontFeatures: tabular,
          ),
        ),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    ),
  );
}
