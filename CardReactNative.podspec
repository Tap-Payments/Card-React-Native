require "json"
require_relative "ios/tap_spm"

package = JSON.parse(File.read(File.join(__dir__, "package.json")))
folly_compiler_flags = '-DFOLLY_NO_CONFIG -DFOLLY_MOBILE=1 -DFOLLY_USE_LIBCPP=1 -Wno-comma -Wno-shorten-64-to-32'

Pod::Spec.new do |s|
  # No dashes: CocoaPods derives the module name from the pod name, and a pod whose name is not a
  # valid identifier gets a different module name (card-react-native became card_react_native).
  # React Native 0.87 and 0.88 assume the two match when they rewrite module map paths for pods
  # that use spm_dependency, so CARD_IOS_SPM=1 failed there with "module map file not found".
  s.name         = "CardReactNative"
  s.version      = package["version"]
  s.summary      = package["description"]
  s.homepage     = package["homepage"]
  s.license      = package["license"]
  s.authors      = package["author"]

  s.platforms    = { :ios => "15.0" }
  s.source       = { :git => "https://github.com/Tap-Payments/Card-React-Native.git", :tag => "v#{s.version}" }

  s.source_files = "ios/**/*.{h,m,mm,swift}"

  
  # Card-iOS comes from CocoaPods by default. CocoaPods trunk became read-only in December 2026 and
  # stops at 1.0.10; 1.0.11 is published to Tap's spec repo (https://github.com/Tap-Payments/PodSpecs).
  # Apps whose Podfile lists that source get 1.0.11, the others keep 1.0.10. Run
  # `CARD_IOS_SPM=1 pod install` to take Card-iOS 1.0.11 from its Swift package instead (React
  # Native's spm_dependency adds it to the Pods project).
  card_ios_pod_versions = ['>= 1.0.10', '<= 1.0.11']
  card_ios_spm_version = '1.0.11'
  add_card_ios = lambda do
    if ENV['CARD_IOS_SPM'] == '1'
      unless respond_to?(:spm_dependency, true)
        raise "CARD_IOS_SPM=1 needs React Native 0.75 or later, which provides spm_dependency."
      end
      spm_dependency(s,
        url: 'https://github.com/Tap-Payments/Card-iOS.git',
        requirement: { kind: 'exactVersion', version: card_ios_spm_version },
        products: ['Card-iOS']
      )
    else
      s.dependency 'Card-iOS', *card_ios_pod_versions
    end
    # With other Tap packages on Swift Package Manager, links the shared Swift packages once (ios/tap_spm.rb).
    TapSPM.register(s.name, ENV['CARD_IOS_SPM'] == '1')
  end

  # Use install_modules_dependencies helper to install the dependencies if React Native version >=0.71.0.
  # See https://github.com/facebook/react-native/blob/febf6b7f33fdb4904669f99d795eba4c0f95d7bf/scripts/cocoapods/new_architecture.rb#L79.
  if respond_to?(:install_modules_dependencies, true)
    install_modules_dependencies(s)
    add_card_ios.call
  else
  s.dependency "React-Core"
  add_card_ios.call
  # Don't install the dependencies when we run `pod install` in the old architecture.
  if ENV['RCT_NEW_ARCH_ENABLED'] == '1' then
    s.compiler_flags = folly_compiler_flags + " -DRCT_NEW_ARCH_ENABLED=1"
    s.pod_target_xcconfig    = {
        "HEADER_SEARCH_PATHS" => "\"$(PODS_ROOT)/boost\"",
        "OTHER_CPLUSPLUSFLAGS" => "-DFOLLY_NO_CONFIG -DFOLLY_MOBILE=1 -DFOLLY_USE_LIBCPP=1",
        "CLANG_CXX_LANGUAGE_STANDARD" => "c++17"
    }
    s.dependency "React-RCTFabric"
    s.dependency "React-Codegen"
    s.dependency "RCT-Folly"
    s.dependency "RCTRequired"
    s.dependency "RCTTypeSafety"
    s.dependency "ReactCommon/turbomodule/core"
   end
  end    
end
