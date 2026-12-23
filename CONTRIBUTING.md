# Contributing

Contributions are always welcome, no matter how large or small!

We want this community to be friendly and respectful to each other. Please follow it in all your interactions with the project. Before contributing, please read the [code of conduct](./CODE_OF_CONDUCT.md).

## Development workflow

This project is a monorepo managed using [Yarn workspaces](https://yarnpkg.com/features/workspaces). It contains the following packages:

- The library package in the root directory.
- An example app in the `example/` directory.

Use [Node.js 24 LTS](https://nodejs.org/) as specified in [`.nvmrc`](./.nvmrc). Enable Corepack to use the repository’s Yarn 4.19.0 release, then install the workspace dependencies:

```sh
corepack enable
yarn install --immutable
```

> Use Yarn for the workspace. The React Native 0.78 compatibility check uses npm for its isolated consumer.

The [example app](/example/) runs on React Native 0.89 and demonstrates usage of the library. The library supports React Native 0.78+ and React 19+ with Fabric.

It is configured to use the local version of the library, so any changes you make to the library's source code will be reflected in the example app. Changes to the library's JavaScript code will be reflected in the example app without a rebuild, but native code changes will require a rebuild of the example app.

If you want to use Android Studio or Xcode to edit the native code, you can open the `example/android` or `example/ios` directories respectively in those editors. To edit the Objective-C or Swift files, open `example/ios/GleamExample.xcworkspace` in Xcode and find the source files at `Pods > Development Pods > react-native-gleam`.

To edit the Java or Kotlin files, open `example/android` in Android studio and find the source files at `react-native-gleam` under `Android`.

You can use various commands from the root directory to work with the project.

To start the packager:

```sh
yarn example start
```

To run the example app on Android:

```sh
yarn example android
```

The iOS example uses CocoaPods. Install the pods from `example/`, then launch the app from the repository root:

```sh
cd example
bundle install
RCT_USE_RN_DEP=1 RCT_USE_PREBUILT_RNCORE=1 bundle exec pod install --project-directory=ios
cd ..
yarn example ios
```

The library also ships a `Package.swift` for apps that use Swift Package Manager. CI converts the example to SwiftPM and builds it. To try it locally, use a separate checkout because this command removes CocoaPods from the Xcode project:

```sh
cd example
bundle install
bundle exec yarn react-native spm add --deintegrate --yes
```

To confirm that the app is running with the new architecture, you can check the Metro logs for a message like this:

```sh
Running "GleamExample" with {"fabric":true,"initialProps":{"concurrentRoot":true},"rootTag":1}
```

Note the `"fabric":true` and `"concurrentRoot":true` properties.

Make sure your code passes TypeScript:

```sh
yarn typecheck
```

To check for linting errors, run the following:

```sh
yarn lint
```

To fix formatting errors, run the following:

```sh
yarn lint --fix
```

Run the Jest suite with `yarn test`.

When changing packaging or native integration, rebuild the tracked `lib/` output and check the packed library against React Native 0.78 and React 19.0:

```sh
yarn prepare
./scripts/check-rn-078.sh
```

The check installs the tarball in a temporary consumer, parses the shipped native spec with React Native 0.78 Codegen, checks that iOS Codegen registers the component, runs the Babel Codegen transform, and typechecks the public API. CI also passes `--android` to build the React Native 0.78 app with AGP 8. This option requires JDK 17, Android SDK 35, NDK 27.1.12297006, and CMake 3.22.1.

### Scripts

The `package.json` file contains various scripts for common tasks:

- `yarn install --immutable`: install the locked workspace dependencies.
- `yarn prepare`: regenerate the JavaScript and declaration files in `lib/`.
- `yarn test`: run the Jest suite.
- `yarn typecheck`: type-check files with TypeScript.
- `yarn lint`: lint files with [ESLint](https://eslint.org/).
- `yarn example start`: start the Metro server for the example app.
- `yarn example android`: run the example app on Android.
- `yarn example ios`: run the example app on iOS.

### Sending a pull request

> **Working on your first pull request?** You can learn how from this _free_ series: [How to Contribute to an Open Source Project on GitHub](https://app.egghead.io/playlists/how-to-contribute-to-an-open-source-project-on-github).

When you're sending a pull request:

- Prefer small pull requests focused on one change.
- Verify that linters and tests are passing.
- Review the documentation to make sure it looks good.
- Follow the pull request template when opening a pull request.
- For pull requests that change the API or implementation, discuss with maintainers first by opening an issue.
