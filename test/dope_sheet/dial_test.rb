# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "dope_sheet"

class DialTest < Minitest::Test
  Dial = DopeSheet::Dial

  # How fast a game's time flows: at full speed, eased to a stop at 2 seconds
  # over half a second, and eased back to full speed at 4 over a second.
  RATE = Dial.steady(1.0, ease: :in_out_sine).turn(0.0, at: 2.0, over: 0.5).turn(1.0, at: 4.0, over: 1.0)

  def test_stays_where_it_was_set_until_turned = assert_equal [1.0, 1.0], [RATE.at(-100.0), RATE.at(2.0)]

  def test_moves_to_each_new_setting_along_the_turns_curve = assert_in_delta 0.5, RATE.at(2.25)

  def test_every_turn_moves_along_the_dials_curve = assert_in_delta 0.5, RATE.at(4.5)

  def test_rests_on_each_setting_once_the_turn_is_over = assert_equal [0.0, 0.0, 1.0], [RATE.at(2.5), RATE.at(3.9), RATE.at(5.0)]

  def test_a_turn_starts_from_wherever_the_dial_is_then
    interrupted = Dial.steady(0.0).turn(1.0, at: 0.0, over: 1.0).turn(0.0, at: 0.5, over: 1.0)

    assert_equal [0.5, 0.25, 0.0], [interrupted.at(0.5), interrupted.at(1.0), interrupted.at(1.5)]
  end

  def test_a_turn_ends_where_the_same_tween_ends
    dial = Dial.steady(1.0).turn(0.0, at: 0.5, over: 0.1)

    assert_equal DopeSheet::Tween.new(from: 1.0, to: 0.0, duration: 0.1, start: 0.5).at(0.6), dial.at(0.6)
  end

  def test_a_turn_with_no_time_to_take_sets_the_dial_at_once = assert_equal 3.0, Dial.steady(0.0).turn(3.0, at: 1.0, over: 0.0).at(1.0)

  def test_turns_take_their_places_by_time
    dial = Dial.steady(0.0).turn(2.0, at: 5.0, over: 1.0).turn(1.0, at: 1.0, over: 1.0)

    assert_equal [1.0, 2.0], [dial.at(3.0), dial.at(6.0)]
  end
end
