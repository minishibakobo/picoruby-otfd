class RMT
  def initialize(pin, **timing)
    Board.record(:rmt_open, pin)
  end

  def write(bytes)
    Board.record(:led, bytes)
  end
end
