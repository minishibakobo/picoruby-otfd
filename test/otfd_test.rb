require "board"

class OtfdTest < Picotest::Test
  IDLE = [5, 5, 5] * 2
  # GPIO => [MIDI のノート、LED 1 個に送る GRB]
  BUTTONS = {
    17 => [36, [0, 255, 0]],
    0 => [38, [255, 0, 255]],
    48 => [49, [255, 255, 0]],
    47 => [49, [255, 255, 0]]
  }

  def test_start
    Board.run("otfd", frames: 0)
    assert_equal [{ unit: :ESP32_UART1, baudrate: 31_250, txd_pin: 6, rxd_pin: 5 }], Board.values(:uart_open)
    # LED の電源
    assert_equal [[40, 1]], Board.values(:gpio)
    assert_equal [21], Board.values(:rmt_open)
    BUTTONS.each_key do |pin|
      button = Board.gpio[pin]
      assert_equal [GPIO::IN | GPIO::PULL_UP, GPIO::EDGE_FALL, 150], [button.flags, button.irq_event, button.debounce]
    end
    assert_equal BUTTONS.size, Board.unregistered
  end

  def test_each_button_plays_its_note_and_flashes_its_color
    BUTTONS.each do |pin, (note, color)|
      Board.run("otfd", frames: 2, at: { 2 => -> { Board.press(pin) } })
      assert_equal [[0x99, note, 0x7F]], Board.values(:uart)
      assert_equal [color * 2], Board.values_at(:led, 2)
    end
  end

  def test_goes_back_to_idle
    Board.run("otfd", frames: 11, at: { 3 => -> { Board.press(17) } })
    shown = Board.out.select { |kind, _, _| kind == :led }.map { |_, bytes, frame| [frame, bytes] }
    assert_equal [[1, IDLE], [3, [0, 255, 0] * 2], [6, IDLE], [11, IDLE]], shown
  end
end
