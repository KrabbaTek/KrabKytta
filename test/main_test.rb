# frozen_string_literal: true

require 'minitest/autorun'
require 'open3'
require 'tmpdir'

class MainTest < Minitest::Test
  def test_locations_and_indented_advice_for_files_and_directories
    Dir.mktmpdir do |dir|
      Dir.mkdir File.join(dir, 'MyProject')
      file = 'MyProject/SomeFile.ks'
      File.write(File.join(dir, file), <<~SOURCE)
        val a = 1; print(a);
        while !full { ... }
        var count = 0
        when {
          true -> print(count)
        }
      SOURCE

      [file, 'MyProject'].each do |path|
        cli = File.expand_path('../main.rb', __dir__)
        out, err, status = Open3.capture3(RbConfig.ruby, cli, path, chdir: dir)
        assert status.success?, err
        assert_includes out, "#{file}:1: Line 1 has two or more expressions on one line."
        assert_includes out, "#{file}:2: Line 2 has a while loop with a negated condition.\n  The preferred way"
        assert_includes out, "\n\n  Instead of:\n  while !full { ... }"
        assert_includes out, "#{file}:3: On line 3 you created count"
        assert_includes out, "#{file}:6: At around line 6 there is a when block"
      end
    end
  end
end
