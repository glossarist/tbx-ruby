# frozen_string_literal: true

source "https://rubygems.org"

gemspec

# canon 0.3.131 and 0.3.132 raise NoMethodError (nil tree) in the XML
# equivalence matcher on valid TBX (lutaml/canon#331); 0.2.x compares correctly.
gem "canon", "< 0.3"
gem "lutaml", github: "lutaml/lutaml", branch: "main"
gem "nokogiri"
gem "rake", "~> 13.0"
gem "rspec", "~> 3.0"
gem "rubocop", "~> 1.21"
gem "rubocop-performance"
gem "rubocop-rake"
gem "rubocop-rspec"
