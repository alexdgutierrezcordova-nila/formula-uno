import 'package:flutter_3d_controller/flutter_3d_controller.dart';
import 'package:material_ui/material_ui.dart';

/// El auto modelado en Blender. Durante la vuelta giran las
/// ruedas y la vista rodea el auto.
class CarViewer extends StatefulWidget {
  const CarViewer({super.key, required this.running});
  final bool running;

  @override
  State<CarViewer> createState() => _CarViewerState();
}

class _CarViewerState extends State<CarViewer> {
  final _controller = Flutter3DController();
  bool _loaded = false;
  bool _failed = false;

  @override
  void didUpdateWidget(CarViewer old) {
    super.didUpdateWidget(old);
    if (old.running != widget.running) _applyMotion();
  }

  void _applyMotion() {
    if (!_loaded) return;
    if (widget.running) {
      _controller.playAnimation(animationName: 'Rodar');
      _controller.startRotation(rotationSpeed: 40);
    } else {
      _controller.pauseAnimation();
      _controller.stopRotation();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Si el visor falla, la app sigue sirviendo para registrar vueltas.
    if (_failed) {
      return const Center(child: Text('No se pudo mostrar el auto en 3D'));
    }
    return Flutter3DViewer(
      controller: _controller,
      src: 'assets/models/auto.glb',
      progressBarColor: Theme.of(context).colorScheme.primary,
      onLoad: (_) {
        _loaded = true;
        _controller.setCameraOrbit(38, 72, 108);
        _applyMotion();
      },
      onError: (_) {
        if (mounted) setState(() => _failed = true);
      },
    );
  }
}
