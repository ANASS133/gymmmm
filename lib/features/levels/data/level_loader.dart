import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'level_json_parser.dart';
import 'level_models.dart';

sealed class TrackLoadResult {
  const TrackLoadResult();
}

class TrackNotConfigured extends TrackLoadResult {
  const TrackNotConfigured(this.trackId);
  final String trackId;
}

class TrackLoadError extends TrackLoadResult {
  const TrackLoadError(this.trackId, this.error);
  final String trackId;
  final String error;
}

class TrackLoaded extends TrackLoadResult {
  const TrackLoaded(this.track);
  final TrackDefinition track;
}

class LevelAssetLoader {
  static const assetDirectory = 'lib/forge_levels_v4';

  static String assetPathForTrack(String trackId) =>
      '$assetDirectory/$trackId.json';

  static Future<TrackLoadResult> loadTrack(String trackId) async {
    final assetPath = assetPathForTrack(trackId);
    final String content;
    try {
      content = await rootBundle.loadString(assetPath);
    } on FlutterError {
      return TrackNotConfigured(trackId);
    }

    if (content.trim().isEmpty) return TrackNotConfigured(trackId);

    try {
      final track = LevelJsonParser.parse(content);
      return TrackLoaded(track);
    } catch (e) {
      return TrackLoadError(trackId, e.toString());
    }
  }
}
