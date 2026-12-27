class GPIO
  IN = 1
  OUT = 2
  PULL_UP = 8

  attr_reader :flags

  def initialize(pin, flags)
    @pin = pin
    @flags = flags
    Board.gpio[pin] = self
  end

  def write(value)
    Board.record(:gpio, [@pin, value])
  end
end
