import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app_services.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/models/form_question_model.dart';
import '../../../domain/models/gps_point.dart';
import '../../widgets/common.dart';
import '../form_filler_cubit.dart';

class GpsInput extends StatelessWidget {
  const GpsInput({
    required this.value,
    required this.isEnabled,
    required this.onChanged,
    super.key,
  });

  final GpsPoint? value;
  final bool isEnabled;
  final ValueChanged<Object?> onChanged;

  Future<void> _capture(BuildContext context) async {
    final positions = context.read<FormFillerCubit>().positions();
    final point = await showModalBottomSheet<GpsPoint>(
      context: context,
      showDragHandle: true,
      builder: (_) => _GpsCaptureSheet(positions),
    );
    if (point != null) onChanged(point);
  }

  @override
  Widget build(BuildContext context) {
    final point = value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (point != null) ...[
          Text(
            '${point.latitude.toStringAsFixed(6)}, '
            '${point.longitude.toStringAsFixed(6)}',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          Text(_describeAccuracy(point)),
        ] else if (!isEnabled)
          const Text('Aucune position'),
        if (isEnabled) ...[
          if (point != null) const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _capture(context),
            icon: const Icon(Icons.my_location),
            label: Text(
              point == null ? 'Relever la position' : 'Relever à nouveau',
            ),
          ),
        ],
      ],
    );
  }
}

String _describeAccuracy(GpsPoint point) => point.accuracy.isFinite
    ? 'Précision : ${point.accuracy.round()} m'
    : 'Précision inconnue';

/// Affiche la précision en direct ; l'enquêteur valide quand elle lui convient.
class _GpsCaptureSheet extends StatefulWidget {
  const _GpsCaptureSheet(this.positions);

  final Stream<GpsPoint> positions;

  @override
  State<_GpsCaptureSheet> createState() => _GpsCaptureSheetState();
}

class _GpsCaptureSheetState extends State<_GpsCaptureSheet> {
  static const _goodAccuracy = 10;

  late final StreamSubscription<GpsPoint> _subscription;
  GpsPoint? _best;
  String? _error;

  @override
  void initState() {
    super.initState();
    _subscription = widget.positions.listen(
      (point) {
        final best = _best;
        if (best == null || point.accuracy <= best.accuracy) {
          setState(() => _best = point);
        }
      },
      onError: (Object error) => setState(
        () => _error = error is AppException
            ? error.message
            : 'Position indisponible. Sortez à découvert et réessayez.',
      ),
    );
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final point = _best;
    final isGood = point != null && point.accuracy <= _goodAccuracy;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_error != null)
              NoticeBox(
                message: _error!,
                color: AppColors.error,
                icon: Icons.location_off_outlined,
              )
            else ...[
              if (!isGood) const LinearProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                point == null
                    ? 'Recherche des satellites…'
                    : _describeAccuracy(point),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: isGood ? AppColors.synced : AppColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isGood ? 'Bonne précision : vous pouvez enregistrer.' : 'Restez immobile, à découvert : la précision s\'améliore.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: point == null
                  ? null
                  : () => Navigator.pop(context, point),
              child: const Text('Enregistrer cette position'),
            ),
          ],
        ),
      ),
    );
  }
}

class PhotoInput extends StatefulWidget {
  const PhotoInput({
    required this.question,
    required this.path,
    required this.isEnabled,
    required this.onChanged,
    super.key,
  });

  final FormQuestionModel question;
  final String? path;
  final bool isEnabled;
  final ValueChanged<Object?> onChanged;

  @override
  State<PhotoInput> createState() => _PhotoInputState();
}

class _PhotoInputState extends State<PhotoInput> {
  bool _isCapturing = false;
  String? _error;

  Future<void> _capture() async {
    setState(() {
      _isCapturing = true;
      _error = null;
    });
    String? error;
    try {
      await context.read<FormFillerCubit>().takePhoto(widget.question);
    } on AppException catch (e) {
      error = e.message;
    } on PlatformException {
      error =
          'L\'appareil photo est indisponible. Vérifiez son autorisation dans '
          'les réglages du téléphone.';
    }
    if (!mounted) return;
    setState(() {
      _isCapturing = false;
      _error = error;
    });
  }

  Future<void> _remove() async {
    final confirmed = await confirm(
      context,
      title: 'Supprimer la photo ?',
      message: 'Elle sera effacée de cet appareil.',
      action: 'Supprimer',
      isDestructive: true,
    );
    if (confirmed) widget.onChanged(null);
  }

  @override
  Widget build(BuildContext context) {
    final path = widget.path;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (path != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              context.read<AppServices>().photos.resolve(path),
              height: 220,
              fit: BoxFit.cover,
              // Décodage réduit : les téléphones d'entrée de gamme ont peu de
              // mémoire.
              cacheHeight: 660,
              semanticLabel: widget.question.label,
              errorBuilder: (_, _, _) => const NoticeBox(
                message: 'Photo introuvable sur cet appareil.',
                color: AppColors.error,
                icon: Icons.broken_image_outlined,
              ),
            ),
          )
        else if (!widget.isEnabled)
          const Text('Aucune photo'),
        if (widget.isEnabled) ...[
          if (path != null) const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _isCapturing ? null : _capture,
            icon: const Icon(Icons.photo_camera_outlined),
            label: Text(path == null ? 'Prendre une photo' : 'Reprendre'),
          ),
          if (path != null)
            TextButton.icon(
              onPressed: _remove,
              icon: const Icon(Icons.delete_outline),
              label: const Text('Supprimer la photo'),
            ),
        ],
        if (_error != null) ...[
          const SizedBox(height: 10),
          NoticeBox(
            message: _error!,
            color: AppColors.error,
            icon: Icons.error_outline,
          ),
        ],
      ],
    );
  }
}
