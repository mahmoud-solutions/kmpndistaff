class GateWaitingRequestEntity {
  const GateWaitingRequestEntity({
    required this.letter,
    required this.visitorName,
    required this.destination,
    required this.secondsLeft,
    this.requestId,
  });

  final String letter;
  final String visitorName;
  final String destination;
  final int secondsLeft;

  /// The walk-in request on the server (backend build).
  final String? requestId;
}
