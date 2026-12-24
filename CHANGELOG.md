# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed

- Claude Code plugin: align its version with the library and update the `/gleam` skill with missing-data, sizing, `borderRadius` and dynamic color guidance
- Claude Code plugin: remove the `gleam` command that duplicated the skill, and make the skill manual-only with `disable-model-invocation`

## [1.2.0] - 2026-12-23

### Added

- iOS: ship a `Package.swift` so apps that use Swift Package Manager (the default for new React Native 0.89 projects) can autolink the library. CocoaPods is still supported.

### Changed

- Update the development environment and example app to React Native 0.89.1, Node 24 LTS, Yarn 4.19.0, TypeScript 6.0, and React Native Builder Bob 0.44. The iOS example uses CocoaPods.
- Use the host app’s Android build plugins with AGP 8 and 9, and verify the packed library with React Native 0.78 and React 19.0 in CI.
- Migrate the Jest suite to React Native Testing Library 14 and Test Renderer, run it in a dedicated CI job, and pin GitHub Actions to full commit SHAs.
- Refresh the generated library and dependency lockfiles. The library supports React Native 0.78+ and React 19+ with Fabric.

### Fixed

- iOS: register `GleamView` as a Fabric component on React Native 0.78 and 0.79, where it was missing from the generated component provider
- Android: compute shimmer progress in double precision so the animation stays smooth on devices that have been awake for several days
- iOS: re-resolve `PlatformColor` / `DynamicColorIOS` values when the light/dark appearance changes
- Reduce Motion: the static skeleton now honors non-string colors such as `PlatformColor` instead of falling back to the default gray
- Accessibility: keep `accessibilityState.busy` when a custom `accessibilityState` is passed to a `GleamView` with `GleamView.Line` children

## [1.1.1] - 2026-11-05

### Fixed

- Restore React Native 0.78 Codegen imports and public type compatibility while retaining support for the Strict TypeScript API in newer React Native versions.
- Align the CocoaPods source tag with the repository's `v{version}` release tags.

### Changed

- Update the development environment and example app to React Native 0.88.1 and React 19.3.1, including the Jest preset, Android build configuration, and iOS `SceneDelegate` lifecycle.
- Refresh generated library artifacts and dependency lockfiles. The library still requires React 19+ and React Native 0.78+ with Fabric.

## [1.1.0] - 2026-08-27

### Added

- Accessibility: set `accessibilityState.busy` automatically while `loading={true}`
- Reduce Motion: render a static `baseColor` skeleton when the system setting is enabled (no shimmer animation)
- DEV warning when `loading` is omitted but `children` are present (defaults to `true`)
- Example app: Reduce Motion banner, wrapped Lines demo, accessibility labels

### Changed

- `GleamView.Line` nested inside `View` or Fragment wrappers is detected on the first render — stable ref, no NativeGleamView→View flip

### Fixed

- CI: add missing CocoaPods cache step referenced by the iOS build job
- CI: always run `pod install` after cache restore (codegen needs fresh `build/generated`)
- CI: stop caching `vendor/bundle` (stale gems broke Ruby 3.4 pod install)
- Example: add `nkf` and `base64` gems for Ruby 3.4 / CocoaPods compatibility
- `GleamView.Line` detection no longer walks custom component `children` (avoids disabling the parent shimmer when a nested `GleamView` owns those Lines) (#8)

## [1.0.6] - 2026-05-15

### Fixed

- iOS/Android: reset recycled `GleamView` loaded state so reused native views do not stay visually loaded (#6)

## [1.0.5] - 2026-03-31

### Fixed

- iOS: resync visual state on ancestor `display: 'none'` removal via KVO observer on `self.hidden`
- Android: resync visual state on ancestor visibility change via `onVisibilityChanged` override

## [1.0.4] - 2026-03-31

### Fixed

- iOS: resync visual state after `display: 'none'` and window changes — Fabric maps `display: 'none'` to `UIView.hidden=YES` without triggering `layoutSubviews`, so the v1.0.3 fix was insufficient (#4)
- iOS: let loading transitions complete even when the view is hidden or has no window, preventing stuck shimmer state after security lock overlays or app background/foreground cycles
- iOS: add `didMoveToWindow` handler to resync state on window re-attachment, mirroring Android's existing `onAttachedToWindow` path

## [1.0.3] - 2026-03-31

### Fixed

- iOS: sync visual state in `layoutSubviews` when `loading=NO` — fixes GleamView stuck in shimmer after `loading` transitions while parent has `display: 'none'` (#3)

## [1.0.2] - 2026-03-29

### Changed

- `/gleam` skill scans for all shimmer/skeleton/reanimated/moti patterns

## [1.0.1] - 2026-03-22

### Fixed

- Android: clamp `blendColor` RGBA channels to 0–255
- Android: clear animator listeners before cancel on detach/cleanup
- Android: snapshot SharedClock views list before frame iteration
- iOS: null check after `calloc` in shared clock buffer allocation
- iOS: guard against NaN/Infinity in `speed`, `delay`, `transitionDuration`

### Added

- JSDoc with `@default` tags on all NativeProps and GleamLineProps
- Claude Code plugin with `/gleam` setup command

## [1.0.0] - 2026-03-22

First stable release.

### Added

- `GleamView` component — native shimmer/skeleton loading for React Native (Fabric)
- `GleamView.Line` compound component for multi-line skeleton layouts
- Three animation directions: `LeftToRight`, `RightToLeft`, `TopToBottom`
- Three transition styles: `Fade`, `Shrink`, `Collapse`
- `intensity` prop for subtle shimmer effects (0–1)
- `delay` prop for staggered skeleton patterns
- `onTransitionEnd` callback with `finished` flag (supports interruption detection)
- Shared clock on both platforms — all shimmer instances with the same speed stay in sync
- iOS: `CAGradientLayer` + `CADisplayLink` driven animation
- Android: `Choreographer` + `LinearGradient` shader via `dispatchDraw`

### Notes

- Fabric-only (New Architecture) — no Paper/old architecture support
- Requires React 19+ and React Native 0.78+
- The shimmer overlay supports uniform `borderRadius` only — per-corner radii are not applied to the shimmer
- When `GleamView.Line` children are present, the parent renders as a plain `View`. Use `onTransitionEnd` on individual lines, not the parent.

[Unreleased]: https://github.com/RamboWasReal/react-native-gleam/compare/v1.2.0...HEAD
[1.2.0]: https://github.com/RamboWasReal/react-native-gleam/compare/v1.1.1...v1.2.0
[1.1.1]: https://github.com/RamboWasReal/react-native-gleam/compare/v1.1.0...v1.1.1
[1.1.0]: https://github.com/RamboWasReal/react-native-gleam/compare/v1.0.6...v1.1.0
[1.0.6]: https://github.com/RamboWasReal/react-native-gleam/compare/v1.0.5...v1.0.6
[1.0.5]: https://github.com/RamboWasReal/react-native-gleam/compare/v1.0.4...v1.0.5
[1.0.4]: https://github.com/RamboWasReal/react-native-gleam/compare/v1.0.3...v1.0.4
[1.0.3]: https://github.com/RamboWasReal/react-native-gleam/compare/v1.0.2...v1.0.3
[1.0.2]: https://github.com/RamboWasReal/react-native-gleam/compare/v1.0.1...v1.0.2
[1.0.1]: https://github.com/RamboWasReal/react-native-gleam/compare/v1.0.0...v1.0.1
[1.0.0]: https://github.com/RamboWasReal/react-native-gleam/releases/tag/v1.0.0
