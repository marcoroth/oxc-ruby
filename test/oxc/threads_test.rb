# frozen_string_literal: true

require "test_helper"

module Oxc
  class ThreadsTest < Minitest::Spec
    SCRIPT = (1..50_000).map { |index| "export const value#{index} = #{index};" }.join("\n")

    test "keeps reading the source it was given while another thread changes it" do
      expected = Oxc.minify(SCRIPT).code
      source = +"" << SCRIPT

      started = Queue.new

      changer = Thread.new do
        started.pop
        (source.bytesize - 1).step(0, -4096) { |offset| source.setbyte(offset, "@".ord) }
      end

      started << true
      actual = Oxc.minify(source).code
      changer.join

      assert_equal expected, actual
    end
  end
end
