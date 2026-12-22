# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "dope_sheet"

class TypistTest < Minitest::Test
  Typist = DopeSheet::Typist

  # About 16 keys a second, each key 0.6 to 1.4 times as long as the average.
  TYPIST = Typist.new(per_second: 16, seed: 3)
  TYPING = TYPIST.type("gem push", at: 0.45)

  def test_the_first_key_falls_when_typing_starts = assert_equal 0.45, TYPING.times.first

  def test_each_key_falls_later_by_a_varied_gap_around_the_average
    gaps = TYPING.times.each_cons(2).map { |earlier, later| later - earlier }

    assert_equal 7, gaps.size
    gaps.each { assert_includes (0.6 / 16)..(1.4 / 16), it }
    refute_equal 1, gaps.uniq.size
  end

  def test_the_same_seed_types_the_same_way_every_time = assert_equal TYPING, TYPIST.type("gem push", at: 0.45)

  def test_another_seed_types_another_way = refute_equal TYPING.times, TYPIST.with(seed: 5).type("gem push", at: 0.45).times

  def test_shows_what_has_been_typed_by_a_time
    assert_equal ["", "g", "gem push"], [TYPING.shown_at(0.4), TYPING.shown_at(0.45), TYPING.shown_at(2.0)]
    assert_equal 8, TYPING.count_at(2.0)
  end

  def test_an_empty_string_has_no_keys = assert_empty TYPIST.type("", at: 1.0).times
end
