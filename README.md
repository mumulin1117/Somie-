# somie

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## CircleCI iOS 打包

master 分支 → Fastlane 签名 → Flutter IPA → App Store Connect 上传流程。
Flutter 版本为 3.44.0，Xcode 为 26.5；H5 使用 assets/somie.zip，无需额外构建。

应用标识、团队、Scheme、App 名称、导出类型及 ASC Key ID 直接写在
.circleci/config.yml 的 environment 中。保留项目现有 AuthKey_*.p8 文件并提交到仓库，
签名继续使用 fastlane/Matchfile 中的证书仓库，以及原来成功打包时已有的
FASTLANE_USER、ASC_ISSUER_ID、MATCH_PASSWORD 和仓库访问配置，不新增后台配置项。

iOS 版本号和构建号由 Xcode Runner 的 MARKETING_VERSION、CURRENT_PROJECT_VERSION
管理；打包时以这两个设置为准。产物包括 IPA、Dart 混淆符号和 iOS dSYM。
