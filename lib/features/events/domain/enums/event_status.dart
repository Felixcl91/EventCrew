enum EventStatus {
  pending,
  inProgress,
  completed,
  cancelled;

  List<EventStatus> get allowedTransitions {
    return switch (this) {
      EventStatus.pending => const [
        EventStatus.inProgress,
        EventStatus.cancelled,
      ],
      EventStatus.inProgress => const [
        EventStatus.completed,
        EventStatus.cancelled,
      ],
      EventStatus.completed => const [],
      EventStatus.cancelled => const [],
    };
  }

  bool canTransitionTo(EventStatus status) {
    return allowedTransitions.contains(status);
  }
}
