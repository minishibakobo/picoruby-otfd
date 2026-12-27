# appが使うmrbgem。Rakefileが、R2P2-ESP32のbuild_config/xtensa-esp-femtoruby.rbの後ろに足す
MRuby.targets["esp32-femtoruby"].instance_eval do
  gem gemdir: File.expand_path("../../../mrbgems/picoruby-ws2812", __dir__)
end
