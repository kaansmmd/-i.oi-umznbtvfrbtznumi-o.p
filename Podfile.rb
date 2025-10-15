platform :ios, '14.0'
use_frameworks!

target 'ApkRunner' do
  # Main app target - no external dependencies needed for WebKit/SwiftUI
  
  # Uncomment if you need additional dependencies:
  # pod 'Alamofire', '~> 5.6'
  # pod 'SwiftyJSON', '~> 5.0'
  
  target 'ApkRunnerTests' do
    inherit! :search_paths
    # Pods for testing
  end

  target 'ApkRunnerUITests' do
    inherit! :search_paths
    # Pods for UI testing
  end
end

post_install do |installer|
  installer.pods_project.targets.each do |target|
    target.build_configurations.each do |config|
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '14.0'
      config.build_settings['CODE_SIGNING_ALLOWED'] = 'YES'
      config.build_settings['CODE_SIGNING_REQUIRED'] = 'YES'
    end
  end
end