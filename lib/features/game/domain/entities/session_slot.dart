enum SessionSlot { difficulty, daily, id }

extension SessionSlotKey on SessionSlot {
  String get prefKey => switch (this) {
        SessionSlot.difficulty => 'binarix_session_difficulty',
        SessionSlot.daily      => 'binarix_session_daily',
        SessionSlot.id         => 'binarix_session_id',
      };
}
