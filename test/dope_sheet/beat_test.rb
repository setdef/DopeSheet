# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "dope_sheet"

class BeatTest < Minitest::Test
  Beat = DopeSheet::Beat

  # A twelve-frame beat at 24 frames a second.
  HALF_SECOND = Beat.new(length: 0.5)

  def test_says_when_a_count_of_beats_falls = assert_equal [0.0, 1.5, 1.75], [HALF_SECOND.at(0), HALF_SECOND.at(3), HALF_SECOND.at(3.5)]

  def test_finds_the_nearest_beat_to_a_time = assert_equal [7.5, 8.0], [HALF_SECOND.nearest(7.7), HALF_SECOND.nearest(7.8)]

  def test_lists_the_beats_that_fall_in_a_span = assert_equal [1.0, 1.5, 2.0, 2.5], HALF_SECOND.within(0.75...3.0)

  def test_a_span_that_ends_on_a_beat_includes_it_when_closed = assert_equal [2.0, 2.5, 3.0], HALF_SECOND.within(2.0..3.0)

  def test_a_span_between_beats_has_none = assert_empty HALF_SECOND.within(1.1..1.4)

  def test_beats_can_count_from_another_time_than_0
    bars = Beat.new(length: 2.0, origin: 19.5)

    assert_equal [19.5, 21.5, 23.5], bars.within(19.5...25.0)
    assert_equal [23.5, 17.5], [bars.at(2), bars.nearest(17.0)]
  end
end
