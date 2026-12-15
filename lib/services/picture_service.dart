import '../data/picture_quiz.dart';
import 'backend.dart';

/// Gives screens the picture-quiz sets: from the server when connected
/// (so new pictures arrive without a new app), otherwise the pictures
/// built into the app. Asks the server again each time the Pictures tab
/// opens, and keeps the last answer for the daily quiz.
class PictureService {
  PictureService._();

  static final PictureService instance = PictureService._();

  List<PictureSet>? _fromServer;

  /// The newest sets known right now (built-in until the server answers).
  List<PictureSet> get current => _fromServer ?? pictureSets;

  /// Asks the server for the latest sets.
  Future<List<PictureSet>> load() async {
    final sets = await Backend.instance.fetchPictureSets();
    if (sets != null && sets.isNotEmpty) _fromServer = sets;
    return current;
  }

  /// Tests: forget what the server sent.
  void reset() => _fromServer = null;
}
