# appとR2P2-ESP32 (PicoRubyのruntime) から、板のfirmwareを作って焼く。
# rakeとpicorakeの両方で動く書き方 (https://github.com/minishibakobo/picorake のREADMEの表) にする

TARGET = "esp32s3"
APPS = "src_components/R2P2-ESP32/storage/home"

# R2P2-ESP32 0.5.0に、submoduleのPicoRubyを4.1.0にした物
R2P2_URL = "https://github.com/picoruby/R2P2-ESP32.git"
R2P2_COMMIT = "bdb575aeeb61292dfe5a0b007968599a63700b90"
# そのR2P2-ESP32がbuildを確かめているESP-IDF
IDF_VERSION = "v5.5"

R2P2 = "#{__dir__}/components/R2P2-ESP32"
PICORUBY = "#{R2P2}/components/picoruby-esp32/picoruby"
BUILD_CONFIG = "components/picoruby-esp32/build_config/xtensa-esp-femtoruby.rb"

IDF_PATH = ENV["IDF_PATH"] || "#{ENV['HOME']}/esp/esp-idf"
BUILD_ENV = {
  "IDF_PATH" => IDF_PATH,
  # R2P2-ESP32の.ruby-versionでなく、このrepoのCRubyで動かす
  "RBENV_VERSION" => File.read("#{__dir__}/.ruby-version").strip,
  # `rake flash`と`rake monitor`が使うesp_flash
  "BUNDLE_GEMFILE" => "#{__dir__}/Gemfile",
  # VMが走るtaskのstack (byte)。R2P2-ESP32の既定は8192
  "PICORB_TASK_STACK_SIZE" => "24576",
  "FLASH_BAUD" => ENV["FLASH_BAUD"] || "115200"
}

# ESP-IDFの環境で、R2P2-ESP32の中で動かす。monitorがkeyを読むので、shでなくsystem
def in_idf(*command)
  abort "ESP-IDFが#{IDF_PATH}に無い。IDF_PATHで場所を渡す" unless File.file?("#{IDF_PATH}/export.sh")

  puts command.join(" ")
  $stdout.flush
  system(BUILD_ENV, "bash", "-c", '. "$IDF_PATH/export.sh" && exec "$@"', "bash", *command, chdir: R2P2) or
    abort "失敗: #{command.join(' ')}"
end

def git_output(dir, *args)
  IO.popen(["git", "-C", dir, *args]) { |io| io.read }
end

def check_r2p2
  abort "#{R2P2}が無い。rake initで作る" unless File.directory?("#{R2P2}/.git")
  return if git_output(R2P2, "rev-parse", "HEAD").strip == R2P2_COMMIT

  abort "#{R2P2}がRakefileのcommitと違う。rake updateで作り直す"
end

def fetch_r2p2
  unless File.directory?("#{R2P2}/.git")
    sh "git", "init", "--quiet", R2P2
    sh "git", "-C", R2P2, "remote", "add", "origin", R2P2_URL
    sh "git", "-C", R2P2, "fetch", "--depth", "1", "origin", R2P2_COMMIT
    sh "git", "-C", R2P2, "checkout", "--quiet", "--detach", R2P2_COMMIT
  end
  check_r2p2
  sh "git", "-C", R2P2, "submodule", "update", "--init", "--depth", "1"
  sh "git", "-C", PICORUBY, "submodule", "update", "--init", "--depth", "1"
  sh "git", "-C", "#{PICORUBY}/mrbgems/picoruby-r2p2/lib/pico-sdk", "submodule", "update", "--init", "--depth", "1", "lib/mbedtls"

  # testはpico.lockのPicoRubyで回る。firmwareと同じ物に限る
  return if File.read("#{__dir__}/pico.lock").include?(git_output(PICORUBY, "rev-parse", "HEAD").strip)

  abort "R2P2-ESP32のPicoRubyとpico.lockのcommitが違う"
end

# 中身が同じfileには触らない。CMakeは、mtimeが新しいとPicoRubyを全部作り直す
def put(path, content)
  return if File.file?(path) && File.binread(path) == content

  mkdir_p File.dirname(path) unless File.directory?(File.dirname(path))
  File.open(path, "wb") { |file| file.write(content) }
end

def files_in(dir)
  Dir["#{dir}/**/*"].select { |path| File.file?(path) }
end

# mrbgemとその設定
def place_gems
  source = "#{__dir__}/src_components/R2P2-ESP32/mrbgems"
  dest = "#{R2P2}/mrbgems"
  names = files_in(source).map { |path| path.delete_prefix("#{source}/") }
  names.each { |name| put "#{dest}/#{name}", File.binread("#{source}/#{name}") }
  files_in(dest).each { |path| rm_f path unless names.include?(path.delete_prefix("#{dest}/")) }

  put "#{R2P2}/#{BUILD_CONFIG}", git_output(R2P2, "show", "HEAD:#{BUILD_CONFIG}") + File.read("#{__dir__}/build_config/app_gems.rb")
end

# 板の/homeに入る物。APPで選んだ物がapp.mrbになり、起動の時に動く
def place_apps
  app = ENV["APP"]
  abort "#{APPS}/#{app}.rbが無い" if app && !File.file?("#{__dir__}/#{APPS}/#{app}.rb")

  home = "#{R2P2}/storage/home"
  mkdir_p home
  Dir["#{home}/*.{rb,mrb}"].each { |path| rm_f path }
  Dir["#{__dir__}/#{APPS}/*.rb"].each do |path|
    name = File.basename(path, ".rb")
    cp path, "#{home}/#{name}.rb"
    sh "#{PICORUBY}/bin/mrbc", "-o", "#{home}/#{name}.mrb", path
  end
  if app
    cp "#{home}/#{app}.mrb", "#{home}/app.mrb"
  else
    puts "APPの指定が無いので、起動の時に動くapp.mrbは作らない"
  end
end

def build
  check_r2p2
  place_gems
  place_apps
  in_idf "rake", "native:femtoruby:build"
end

# 前のbuildを捨てて、mrbcと板の種類の設定からやり直す
def clean_build
  check_r2p2
  rm_rf ["#{R2P2}/build", "#{R2P2}/sdkconfig"] + Dir["#{PICORUBY}/build/*"]
  sh BUILD_ENV.merge("MRUBY_CONFIG" => "mrbc"), "rake", chdir: PICORUBY
  place_gems
  in_idf "idf.py", "-D", "PICORB_VM=mrubyc", "set-target", TARGET
  build
end

task default: %w[build flash monitor]

desc "初期セットアップ：R2P2-ESP32の取得、flashのgemの導入、ビルド (APP=名前)"
task :init do
  sh BUILD_ENV, "bundle", "install"
  fetch_r2p2
  clean_build
end

desc "更新：components/R2P2-ESP32を消して、Rakefileの版で初期セットアップ (APP=名前)"
task :update do
  rm_rf R2P2
  Rake::Task["init"].invoke
end

desc "クリーンビルド：前のビルドを消してビルド (APP=名前)"
task(:cleanbuild) { clean_build }

desc "全体ビルド：cleanbuildと同じ"
task buildall: :cleanbuild

desc "ビルド：変わった所だけビルド (APP=名前)"
task(:build) { build }

desc "フラッシュ：ESP32に書き込み (PORT=シリアルポート)"
task(:flash) { in_idf "bundle", "exec", "rake", "flash" }

desc "モニタ：ESP32のシリアル出力。終了はCtrl-] (PORT=シリアルポート)"
task(:monitor) { in_idf "bundle", "exec", "rake", "monitor" }

desc "環境チェック：ESP-IDFとcompilerの確認"
task :check_env do
  check_r2p2
  in_idf "sh", "-c", <<~SHELL
    for name in python cmake xtensa-#{TARGET}-elf-gcc idf.py; do
      command -v "$name" || { echo "${name}が無い"; exit 1; }
    done
    idf.py --version
    idf.py --version | grep -q "#{IDF_VERSION}" || { echo "R2P2-ESP32はESP-IDF #{IDF_VERSION}で確かめられている"; exit 1; }
  SHELL
end

desc "検査：全部のappのcompileと、部品の代わりを使ったappの動作。板もESP-IDFも不要"
task(:test) { sh "pico", "test" }

desc "Lint：CRubyで動くcodeをRuboCopで確認"
task :lint do
  sh "bundle", "exec", "rubocop", "Gemfile", "Rakefile", "build_config", "src_components/R2P2-ESP32/mrbgems/picoruby-ws2812/mrbgem.rake"
end
