# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2026-12-22

### Added

- `DopeSheet::Sheet` holds a scene's parts, cues, and beat, and says where every part is at any time and which cues fall in a span. `DopeSheet::Cue` is a moment with a name and details.
- `DopeSheet::Track` moves named channels between keyframes, each along the key's curve or one of its own, bent toward a point, or cutting halfway.
- `DopeSheet::Tween` moves one number from one value to another over a duration.
- `DopeSheet::Dial` turns a number to new settings over time, each turn taking over from wherever the number is.
- `DopeSheet::Fade` says how much of something shows as it fades in and out.
- `DopeSheet::Beat` says where beats of a given length fall, and which beat is nearest a time.
- `DopeSheet::Timeline` lays named spans end to end, as scenes of given lengths or as lines that share the time between two times.
- `DopeSheet::Typist` says when each key of a string falls as someone types it, in a rhythm that a seed repeats.
- `DopeSheet::Ease` has Robert Penner's easing curves by name, and takes any lambda as a curve.

[Unreleased]: https://github.com/setdef/DopeSheet/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/setdef/DopeSheet/releases/tag/v0.1.0
