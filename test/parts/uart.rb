class UART
  def initialize(**options)
    Board.record(:uart_open, options)
  end

  def write(data)
    Board.record(:uart, data.bytes)
  end

  def bytes_available
    Board.rx.size
  end

  def read(_length)
    Board.rx.shift.chr
  end

  def clear_rx_buffer
    Board.rx.clear
  end
end
