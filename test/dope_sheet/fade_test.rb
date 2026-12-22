# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "dope_sheet"

class FadeTest < Minitest::Test
  Fade = DopeSheet::Fade

  # A title shown from 1 to 3 seconds, fading in over half a second and out
  # over a quarter.
  TITLE = Fade.new(start: 1.0, finish: 3.0, fade_in: 0.5, fade_out: 0.25)

  def test_is_gone_outside_its_time = assert_equal [0.0, 0.0], [TITLE.at(0.5), TITLE.at(3.5)]

  def test_fades_in_from_its_start = assert_equal [0.0, 0.5, 1.0], [TITLE.at(1.0), TITLE.at(1.25), TITLE.at(1.5)]

  def test_fades_out_to_its_finish = assert_equal [1.0, 0.5, 0.0], [TITLE.at(2.75), TITLE.at(2.875), TITLE.at(3.0)]

  def test_without_a_fade_in_it_is_there_at_once = assert_equal [0.0, 1.0], [Fade.new(start: 1.0).at(0.9), Fade.new(start: 1.0).at(1.0)]

  def test_without_a_finish_it_stays = assert_equal 1.0, Fade.new(start: 0.0, fade_in: 1.0).at(1e9)

  def test_without_a_fade_out_it_is_gone_at_its_finish = assert_equal [1.0, 0.0], [Fade.new(start: 0.0, finish: 2.0).then { [it.at(1.99), it.at(2.0)] }].flatten

  def test_a_short_showing_peaks_where_its_fades_cross = assert_equal 0.5, Fade.new(start: 0.0, finish: 1.0, fade_in: 1.0, fade_out: 1.0).at(0.5)
end
