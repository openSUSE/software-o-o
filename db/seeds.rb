# This file should contain all the record creation needed to seed the database with its default values.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Leap 15.6
leap_15_6 = Distribution.create!(name: 'openSUSE-Leap-15.6', url: 'https://get.opensuse.org/leap/15.6/', obs_repo_names: 'openSUSE:Leap:15.6')
SplitRepository.create!(distribution: leap_15_6, url: 'http://download.opensuse.org/distribution/leap/15.6/repo/oss/')
SplitRepository.create!(distribution: leap_15_6, url: 'http://download.opensuse.org/distribution/leap/15.6/repo/non-oss/')
UpdateinfoRepository.create!(distribution: leap_15_6, url: 'http://download.opensuse.org/update/leap/15.6/oss/')
UpdateinfoRepository.create!(distribution: leap_15_6, url: 'http://download.opensuse.org/update/leap/15.6/non-oss/')
UpdateinfoRepository.create!(distribution: leap_15_6, url: 'http://download.opensuse.org/update/leap/15.6/sle/')

# Leap 16.0
leap_16_0 = Distribution.create!(name: 'openSUSE-Leap-16.0', url: 'https://get.opensuse.org/leap/16.0/', obs_repo_names: 'openSUSE:Leap:16.0')
CombinedRepository.create!(distribution: leap_16_0, url: 'http://download.opensuse.org/distribution/leap/16.0/repo/oss/')
CombinedRepository.create!(distribution: leap_16_0, url: 'http://download.opensuse.org/distribution/leap/16.0/repo/non-oss/')

# Leap 16.1
leap_16_1 = Distribution.create!(name: 'openSUSE-Leap-16.1', url: 'https://get.opensuse.org/leap/16.0/', obs_repo_names: 'openSUSE:Leap:16.1')
CombinedRepository.create!(distribution: leap_16_1, url: 'http://download.opensuse.org/distribution/leap/16.1/repo/oss/')
CombinedRepository.create!(distribution: leap_16_1, url: 'http://download.opensuse.org/distribution/leap/16.1/repo/non-oss/')

# Tumbleweed
tumbleweed = Distribution.create!(name: 'openSUSE-Tumbleweed', url: 'https://get.opensuse.org/tumbleweed', obs_repo_names: 'openSUSE:Factory')
SplitRepository.create!(distribution: tumbleweed, url: 'http://download.opensuse.org/tumbleweed/repo/oss')
SplitRepository.create!(distribution: tumbleweed, url: 'http://download.opensuse.org/tumbleweed/repo/non-oss')
