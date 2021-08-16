require 'firebase_notifier'

class EventNotificationService
  def self.notify event, value
    new.create_event event, value
  end

  def initialize
    @notifier = FirebaseNotifier.new
  end

  def create_event event, value
    @notifier.create_event event, value
  end
end
