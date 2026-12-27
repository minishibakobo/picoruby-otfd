# The apps use the API of this copy (WS2812.new(driver)). ksbmyk/picoruby-ws2812 now has another one
MRuby::Gem::Specification.new('picoruby-ws2812') do |spec|
  spec.license = 'MIT'
  spec.author  = 'Miyuki Koshiba'
  spec.summary = 'Adafruit WS2812 LED driver'

  spec.add_dependency 'picoruby-rmt'
end
