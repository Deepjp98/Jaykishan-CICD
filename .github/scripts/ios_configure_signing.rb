#!/usr/bin/env ruby
# Switches the Runner target's Release config (or the given one, e.g. Release-prod) to manual App Store signing.
# Runs on the CI runner only; the change is never committed.
# Usage: ios_configure_signing.rb <TEAM_ID> <PROFILE_NAME>
require 'xcodeproj'

team, profile, config_name = ARGV
config_name ||= 'Release'
abort 'usage: ios_configure_signing.rb TEAM_ID PROFILE_NAME [CONFIG]' unless team && profile

project = Xcodeproj::Project.open('ios/Runner.xcodeproj')
target = project.targets.find { |t| t.name == 'Runner' } or abort 'Runner target not found'
config = target.build_configurations.find { |c| c.name == config_name } or abort "#{config_name} config not found"

s = config.build_settings
s['CODE_SIGN_STYLE'] = 'Manual'
s['DEVELOPMENT_TEAM'] = team
s['PROVISIONING_PROFILE_SPECIFIER'] = profile
s['CODE_SIGN_IDENTITY'] = 'Apple Distribution'
s['CODE_SIGN_IDENTITY[sdk=iphoneos*]'] = 'Apple Distribution'
project.save
puts "Runner/#{config_name}: manual signing, team=#{team}, profile=#{profile}"
