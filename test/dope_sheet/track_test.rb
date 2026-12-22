# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "dope_sheet"

class TrackTest < Minitest::Test
  Track = DopeSheet::Track
  Move = Track::Move

  # A card dealt from the pile at the left to a hand at the right: lifted at
  # 1 second, across by 2, and turned face up on the way.
  DEAL = Track.new(steps: %i[layer])
    .key(1.0, x: 100.0, y: 500.0, flip: 0.0, layer: 1)
    .key(2.0, ease: :out_cubic, x: 900.0, flip: Move.new(to: 1.0, ease: :in_out_cubic), layer: 9)

  def test_is_nowhere_before_its_first_key = assert_nil DEAL.at(0.5)

  def test_is_at_a_key_at_its_time = assert_equal({ x: 100.0, y: 500.0, flip: 0.0, layer: 1 }, DEAL.at(1.0))

  def test_holds_its_last_key_after_it = assert_equal({ x: 900.0, y: 500.0, flip: 1.0, layer: 9 }, DEAL.at(3.0))

  def test_moves_to_each_key_along_that_keys_curve = assert_equal 800.0, DEAL.at(1.5)[:x]

  def test_a_channel_can_move_along_a_curve_of_its_own = assert_equal 0.5, DEAL.at(1.5)[:flip]

  def test_a_stepped_channel_cuts_to_its_next_value_halfway_along_the_eased_motion = assert_equal [1, 9], [DEAL.at(1.2)[:layer], DEAL.at(1.25)[:layer]]

  def test_a_channel_can_bend_toward_a_point_on_the_way
    arc = Track.new.key(0.0, x: 0.0).key(1.0, x: Move.new(to: 100.0, bend: 100.0))

    assert_equal [75.0, 100.0], [arc.at(0.5)[:x], arc.at(1.0)[:x]]
  end

  def test_a_key_changes_only_the_channels_it_names = assert_equal 500.0, DEAL.at(1.5)[:y]

  def test_a_key_can_change_only_the_channels_of_the_first = assert_raises(KeyError) { DEAL.key(4.0, z: 1.0) }

  def test_holds_still_until_a_hold = assert_equal 900.0, DEAL.hold(2.5).key(3.5, x: 0.0).at(2.5)[:x]

  def test_keys_take_their_places_by_time
    track = DEAL.key(1.5, x: 300.0)

    assert_equal [1.0, 1.5, 2.0], track.keys.map(&:time)
    assert_equal 300.0, track.at(1.5)[:x]
  end

  def test_of_two_keys_at_one_time_the_later_added_counts_from_then_on
    track = DEAL.key(2.0, x: 50.0)

    assert_equal [900.0, 50.0], track.keys.last(2).map { it.values[:x] }
    assert_equal 50.0, track.at(2.0)[:x]
  end

  def test_before_forgets_the_keys_from_a_time_on = assert_equal [1.0], DEAL.before(2.0).keys.map(&:time)

  def test_from_starts_over_where_the_motion_is
    track = DEAL.from(1.5).key(2.5, x: 0.0)

    assert_equal [1.0, 1.5, 2.5], track.keys.map(&:time)
    assert_equal 400.0, track.at(2.0)[:x]
  end

  def test_from_a_time_before_the_first_key_changes_nothing = assert_equal DEAL, DEAL.from(0.0)

  def test_starts_and_finishes_with_its_first_and_last_keys = assert_equal [1.0, 2.0], [DEAL.start, DEAL.finish]

  def test_an_empty_track_starts_and_finishes_at_0_and_is_nowhere = assert_equal [0.0, 0.0, nil, nil], [Track.new.start, Track.new.finish, Track.new.last, Track.new.at(0.0)]
end
