import 'package:equatable/equatable.dart';

/// A voice note recorded on this phone: the audio file and its length.
class VoiceNote extends Equatable {
  const VoiceNote({required this.filePath, required this.seconds});

  /// The recorded file (AAC in an .m4a container).
  final String filePath;

  final int seconds;

  @override
  List<Object?> get props => [filePath, seconds];
}
