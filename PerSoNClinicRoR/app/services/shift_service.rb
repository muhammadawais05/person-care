class ShiftService

  def initialize(scheduled)
    @scheduled = scheduled
  end

  def morning_sifts
    (8..11).map { |h| generate_shift(h) }.compact
  end

  def afternoon_shifts
    (12..14).map { |h| generate_shift(h) }.compact
  end

  def evening_shifts
    (15..22).map { |h| generate_shift(h) }.compact
  end

  private
    def generate_shift(h)
      shift = Tod::Shift.new(Tod::TimeOfDay.new(h), Tod::TimeOfDay.new(h+1))
      format_shift(shift) if current_shifts.select { |cs| cs.overlaps?(shift)}.length < 1
    end

    def current_shifts
      @current_shifts ||= @scheduled.map do |s|
        Tod::Shift.new(Tod::TimeOfDay(s[0].strftime("%H:%M")), Tod::TimeOfDay(s[1].strftime("%H:%M")))
      end.compact
    end

    def format_shift(shift)
      "#{shift.beginning.to_s(:short)} - #{shift.ending.to_s(:short)}"
    end
end
