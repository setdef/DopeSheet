# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "dope_sheet"

class EaseTest < Minitest::Test
  Ease = DopeSheet::Ease

  def test_every_curve_starts_at_0_and_ends_at_1 = Ease::CURVES.each_key do |name|
    assert_in_delta 0.0, Ease.call(name, 0), 1e-15, name
    assert_in_delta 1.0, Ease.call(name, 1), 1e-15, name
  end

  def test_progress_outside_0_to_1_holds_at_the_nearer_end = assert_equal [0.0, 1.0], [Ease.call(:out_cubic, -2), Ease.call(:out_cubic, 3)]

  def test_halfway_along_each_curve
    halfway = {
linear: 0.5,
in_quad: 0.25,
out_quad: 0.75,
in_cubic: 0.125,
out_cubic: 0.875,
out_quint: 0.96875,
in_out_cubic: 0.5,
in_out_sine: 0.5,
smooth: 0.5,
out_back: 1.0876975,
out_elastic: 1.015625,
}

    assert_equal halfway, Ease::CURVES.keys.to_h { [it, Ease.call(it, 0.5).round(7)] }
  end

  def test_in_out_cubic_eases_out_after_halfway = assert_in_delta 0.892, Ease.call(:in_out_cubic, 0.7)

  def test_out_back_overshoots_by_as_much_as_it_is_given
    assert_operator Ease.call(Ease.out_back(1.55), 0.7), :<, Ease.call(:out_back, 0.7)
    assert_in_delta 1.0, Ease.call(Ease.out_back(0), 0.999), 0.001
  end

  def test_a_curve_can_be_any_lambda = assert_equal 0.5, Ease.call(-> (progress) { progress / 2 }, 1)

  def test_a_curve_done_by_a_share_of_the_way_holds_its_end_after_it
    early = Ease.done_by(:smooth, 0.5)

    assert_equal [0.5, 1.0, 1.0], [Ease.call(early, 0.25), Ease.call(early, 0.5), Ease.call(early, 0.9)]
  end

  def test_an_unknown_name_is_an_error = assert_raises(KeyError) { Ease.call(:bounce, 0.5) }
end
