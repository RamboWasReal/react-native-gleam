#!/usr/bin/env bash
set -euo pipefail

rn_version=0.78.3

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
consumer_dir="$(mktemp -d "${TMPDIR:-/tmp}/gleam-rn-078.XXXXXX")"
trap 'rm -rf "$consumer_dir"' EXIT

cd "$repo_root"
yarn pack --out "$consumer_dir/gleam.tgz"

cd "$consumer_dir"
printf '{"name":"gleam-rn-078-consumer","private":true}\n' > package.json
npm install --no-audit --no-fund ./gleam.tgz react@19.0.0 "react-native@$rn_version" \
  @types/react@~19.0.0 typescript@~6.0.3 @babel/core@^7 "@react-native/babel-preset@$rn_version"

node <<'NODE'
const assert = require('node:assert/strict');
const path = require('node:path');
const { createRequire } = require('node:module');
const babel = require('@babel/core');

const rnRequire = createRequire(require.resolve('react-native/package.json'));
const { TypeScriptParser } = rnRequire('@react-native/codegen/lib/parsers/typescript/parser');
const packagePath = require.resolve('react-native-gleam/package.json');
const { codegenConfig } = require(packagePath);
const spec = path.join(path.dirname(packagePath), codegenConfig.jsSrcsDir, 'GleamViewNativeComponent.ts');
const schema = new TypeScriptParser().parseFile(spec);
assert.ok(schema.modules.GleamView.components.GleamView);
console.log('React Native 0.78 Codegen parsed the shipped GleamView spec');

const { code } = babel.transformFileSync(spec, {
  babelrc: false,
  configFile: false,
  presets: ['module:@react-native/babel-preset'],
});
assert.match(code, /__INTERNAL_VIEW_CONFIG/);
assert.doesNotMatch(code, /codegenNativeComponent/);
console.log('React Native 0.78 Babel generated the GleamView view config');
NODE

node node_modules/react-native/scripts/generate-codegen-artifacts.js -p . -t ios -o ios-codegen > ios-codegen.log 2>&1 \
  || { cat ios-codegen.log; exit 1; }
provider="$(find ios-codegen -name RCTThirdPartyComponentsProvider.mm)"
grep -q '@"GleamView": NSClassFromString(@"GleamView")' "$provider" \
  || { echo 'GleamView is not registered as a Fabric component on iOS' >&2; exit 1; }
printf 'React Native 0.78 iOS Codegen registered GleamView\n'

cat > consumer.tsx <<'EOF_TS'
import { PlatformColor, Text } from 'react-native';
import { GleamView, GleamDirection, type GleamViewProps } from 'react-native-gleam';

const props: GleamViewProps = {
  loading: true,
  baseColor: PlatformColor('systemGray'),
  direction: GleamDirection.LeftToRight,
  onTransitionEnd: ({ nativeEvent }) => {
    const finished: boolean = nativeEvent.finished;
    console.log(finished);
  },
};

export const Example = (
  <GleamView {...props}>
    <GleamView.Line style={{ height: 20 }}>
      <Text>Content</Text>
    </GleamView.Line>
  </GleamView>
);
EOF_TS

./node_modules/.bin/tsc --noEmit --strict --module esnext --moduleResolution bundler \
  --jsx react-jsx --lib es2022 --types react consumer.tsx
printf 'React Native 0.78 consumer types compiled successfully\n'

if [[ "${1:-}" == --android ]]; then
  npm install --no-audit --no-fund --save-dev \
    @react-native-community/cli@15.0.1 @react-native-community/cli-platform-android@15.0.1
  template="$(npm pack --silent "@react-native-community/template@$rn_version")"
  tar -xf "$template" --strip-components 2 package/template/android

  cd android
  chmod +x gradlew
  ./gradlew :app:assembleDebug -PreactNativeArchitectures=arm64-v8a --max-workers=6
fi
