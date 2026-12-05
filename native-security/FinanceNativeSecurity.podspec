Pod::Spec.new do |s|
  s.name = 'FinanceNativeSecurity'
  s.version = '1.0.0'
  s.summary = 'Local biometric vault key protection'
  s.license = { :type => 'MIT' }
  s.homepage = 'https://github.com/fgbrjnt7p4-png/Finanz-App'
  s.author = 'Meine Finanzen'
  s.source = { :git => s.homepage + '.git', :tag => s.version.to_s }
  s.source_files = 'ios/**/*.{swift,h,m}'
  s.ios.deployment_target = '14.0'
  s.dependency 'Capacitor'
  s.swift_version = '5.0'
end
