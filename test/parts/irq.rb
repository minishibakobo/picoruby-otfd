require "gpio"

module IRQ
  def self.process
    Board.next_frame
  end

  class Registration
    def unregister
      Board.irq_unregistered
    end
  end
end

class GPIO
  EDGE_FALL = 4

  attr_reader :irq_event, :debounce

  def irq(event, debounce:, capture:, &handler)
    @irq_event = event
    @debounce = debounce
    @capture = capture
    @handler = handler
    IRQ::Registration.new
  end

  def press
    @handler.call(self, @irq_event, @capture)
  end
end
