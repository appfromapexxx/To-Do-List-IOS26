platform :ios, '17.0'

target 'To-Do-List-IOS26' do
  use_frameworks!

  pod 'RealmSwift'
  pod 'ChameleonFramework'
end

post_install do |installer|
  installer.generated_projects.each do |project|
    project.targets.each do |target|
      target.build_configurations.each do |config|
        config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '17.0'
      end
    end
  end
end
