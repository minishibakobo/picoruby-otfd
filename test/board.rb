# 板の代わり。app を書き換えずに 1 つ全部このVMで読み、板に出した物を順に控える。
# app の `loop do` は IRQ.process を毎周呼ぶので、決めた周に来たら StopIteration で抜けさせる
module Board
  HOME = "#{File.dirname(__dir__)}/src_components/R2P2-ESP32/storage/home"

  class << self
    attr_reader :out, :gpio, :rx, :frame, :unregistered

    # frames: 回す周の数。at: { 周 => その周の IRQ.process の中で起きる事 }
    def run(app, frames:, at: {})
      @out = []
      @gpio = {}
      @rx = []
      @unregistered = 0
      @frame = 0
      @frames = frames
      @at = at
      load "#{HOME}/#{app}.rb"
      @out
    end

    def record(kind, value)
      @out << [kind, value, @frame]
    end

    def next_frame
      raise StopIteration if @frame == @frames
      @frame += 1
      action = @at[@frame]
      action.call if action
    end

    def press(pin)
      @gpio[pin].press
    end

    def irq_unregistered
      @unregistered += 1
    end

    # kind に出した物を、出した順に
    def values(kind)
      @out.select { |entry| entry[0] == kind }.map { |entry| entry[1] }
    end

    # その周に kind に出した物
    def values_at(kind, frame)
      @out.select { |entry| entry[0] == kind && entry[2] == frame }.map { |entry| entry[1] }
    end
  end
end

module Kernel
  def sleep_ms(_ms); end
end

$LOAD_PATH.unshift("#{__dir__}/parts", "#{File.dirname(__dir__)}/src_components/R2P2-ESP32/mrbgems/picoruby-ws2812/mrblib")
