# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "yaml"
require "dope_sheet"

# Three films' timing, written on the gem, gives the values the films' own
# code gave at the same times (fixtures/films.yml), to the last bit: their
# scenes, their script, their typing, their beats, a word that fades in and
# out, and a camera that pushes in.
class FilmsProofTest < Minitest::Test
  include DopeSheet

  RECORDED = YAML.safe_load_file(File.join(__dir__, "../fixtures/films.yml"))
  BEAT = Beat.new(length: 0.5)

  # The script's lines by their place in it: the line the word shows on the
  # beat nearest, and the line the word shows until a quarter of a second
  # after.
  WORD_FROM = 5
  WORD_UNTIL = 6

  def test_each_films_scenes = RECORDED.each do |name, film|
    recorded = film.fetch("timeline")
    scenes = recorded.fetch("scenes")
    timeline = Timeline.of(**scenes.to_h { |scene, _, length| [scene.to_sym, length] })

    assert_equal scenes, timeline.spans.map { |scene, span| [scene.to_s, span.start, span.length] }, name
    assert_equal recorded.fetch("seconds"), timeline.finish, name
    assert_equal recorded.fetch("at"), recorded.fetch("at").map { |time, *| [time, *timeline.at(time).then { |scene, since| [scene.to_s, since] }] }, name
  end

  def test_the_script
    recorded = RECORDED.dig("film 1", "script")
    script = self.script

    assert_equal recorded.fetch("starts"), script.spans.values.map(&:start)
    assert_equal recorded.fetch("ends"), script.spans.keys.map { script.end_of(it) }
    assert_equal recorded.fetch("on the beat"), script.spans.values.map { BEAT.nearest(it.start) }
  end

  def test_the_word_that_fades_in_and_out
    recorded = RECORDED.dig("film 1", "word")
    from = BEAT.nearest(script.start_of(WORD_FROM))
    gone = script.start_of(WORD_UNTIL) + 0.25
    fade = Fade.new(start: from, finish: gone, fade_in: 0.06, fade_out: 0.25)

    assert_equal recorded.values_at("at", "from", "gone"), [from, from, gone]
    assert_equal recorded.fetch("opacity"), recorded.fetch("opacity").map { |time, _| [time, fade.at(time)] }
  end

  def test_each_typing = RECORDED.each_value.flat_map { it.fetch("typings", []) }.each do |recorded|
    typist = Typist.new(per_second: recorded.fetch("per_second"), seed: recorded.fetch("seed"))

    assert_equal recorded.fetch("times"), typist.type("x" * recorded.fetch("length"), at: recorded.fetch("from")).times
  end

  def test_where_the_beats_of_each_phrase_fall = RECORDED.each do |name, film|
    film.fetch("phrases").each do |from, to, step, beats|
      assert_equal beats, Beat.new(length: step, origin: from).within(from...to), "#{name} from #{from} to #{to}"
    end
  end

  def test_when_the_folder_changes
    bars = Beat.new(length: BEAT.at(4), origin: 1.0)

    assert_equal RECORDED.dig("film 2", "folder changes"), [0, *(0...5).map { bars.at(it) }]
  end

  def test_the_camera_pushing_in
    recorded = RECORDED.dig("film 2", "camera")
    camera = recorded.fetch("from").zip(recorded.fetch("to")).map do |from, to|
      Tween.new(from:, to:, duration: 1.3, ease: :in_out_cubic, start: recorded.fetch("start"))
    end
    samples = recorded.fetch("samples")

    assert_equal samples, samples.map { |time, *| [time, *camera.map { it.at(time) }] }
  end

  # The first film's script: its lines, by their place, sharing the time from
  # when the prompt is entered to the end of the story.
  private def script
    recorded = RECORDED.dig("film 1", "script")
    holds = recorded.fetch("holds").each_with_index.to_h { |(kind, hold), line| [line, (kind == "seconds") ? Timeline::Seconds.new(hold) : hold] }
    Timeline.sharing(holds, from: recorded.fetch("from"), to: recorded.fetch("to"))
  end
end
