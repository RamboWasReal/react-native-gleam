"use strict";

import { StyleSheet } from 'react-native';
const DEFAULT_BASE_COLOR = '#E0E0E0';
export const gleamStyles = StyleSheet.create({
  hiddenContent: {
    opacity: 0
  }
});
export function resolveBaseColor(baseColor) {
  return baseColor ?? DEFAULT_BASE_COLOR;
}
export function gleamAccessibilityState(loading, existing) {
  if (!loading) {
    return existing ?? undefined;
  }
  return {
    ...existing,
    busy: true
  };
}
//# sourceMappingURL=gleamAccessibility.js.map