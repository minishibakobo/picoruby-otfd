require "board"

# 板に置く .rb は、このVMと同じ版の mrbc で .mrb になる
class CompileTest < Picotest::Test
  def test_every_app_compiles
    apps = Dir["#{Board::HOME}/*.rb"]
    assert_equal false, apps.empty?
    mrbc = "#{File.dirname(RbConfig.ruby)}/mrbc"
    assert_equal [], apps.reject { |app| system(mrbc, "-c", app) }
  end
end
