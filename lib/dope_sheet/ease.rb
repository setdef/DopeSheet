# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  module Ease
    THIRD_OF_A_TURN = 2 * Math::PI / 3
    private_constant :THIRD_OF_A_TURN

    def self.out_back(overshoot = 1.70158) = -> (progress) { back(progress - 1, overshoot) }

    # Penner's out_back, expanded as he wrote it. The factored form gives the
    # same curve but rounds otherwise, and callers may compare exact Floats.
    def self.back(behind, overshoot) = 1 + cubed(behind, overshoot + 1) + (overshoot * (behind ** 2))

    def self.cubed(behind, factor) = factor * (behind ** 3)

    def self.out_elastic(progress) = (progress.zero? || progress >= 1) ? progress : spring(progress) + 1

    def self.spring(progress) = decay(progress) * wave(progress)

    def self.decay(progress) = 2 ** (-10 * progress) #: Float

    def self.wave(progress) = Math.sin(((progress * 10) - 0.75) * THIRD_OF_A_TURN)

    private_class_method :back, :cubed, :decay, :out_elastic, :spring, :wave

    CURVES = {
      linear: -> (progress) { progress }, #: ^(Float) -> Float
      in_quad: -> (progress) { progress ** 2 }, #: ^(Float) -> Float
      out_quad: -> (progress) { 1 - ((1 - progress) ** 2) }, #: ^(Float) -> Float
      in_cubic: -> (progress) { progress ** 3 }, #: ^(Float) -> Float
      out_cubic: -> (progress) { 1 - ((1 - progress) ** 3) }, #: ^(Float) -> Float
      out_quint: -> (progress) { 1 - ((1 - progress) ** 5) }, #: ^(Float) -> Float
      in_out_cubic: -> (progress) { (progress < 0.5) ? 4 * (progress ** 3) : 1 - ((((-2 * progress) + 2) ** 3) / 2) }, #: ^(Float) -> Float
      in_out_sine: -> (progress) { -(Math.cos(Math::PI * progress) - 1) / 2 }, #: ^(Float) -> Float
      smooth: -> (progress) { progress * progress * (3 - (2 * progress)) }, #: ^(Float) -> Float
      out_back:,
      out_elastic: -> (progress) { out_elastic(progress) },
    }.freeze

    def self.[](curve) = curve.is_a?(Symbol) ? CURVES.fetch(curve) : curve

    def self.call(curve, progress) = self[curve].call(progress.to_f.clamp(0.0, 1.0))

    def self.done_by(curve, share) = -> (progress) { call(curve, progress / share) }
  end
end
