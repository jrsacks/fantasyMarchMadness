#!/usr/bin/env ruby

require 'openssl'
require 'json'
require 'open-uri'

date = ARGV[0] || Time.now.to_s.split(' ').first.gsub('-', '')
data = JSON.parse(open("https://site.api.espn.com/apis/site/v2/sports/basketball/mens-college-basketball/scoreboard?groups=7&dates=#{date}&limit=100", "User-Agent" => "Mozilla/5.0", ssl_verify_mode: OpenSSL::SSL::VERIFY_NONE).read)
data["events"].each do |game|
  if game["competitions"][0]["conferenceCompetition"]
    start_time = DateTime.parse(game["date"]).new_offset("-0600").to_time
    hour = start_time.hour
    min = start_time.min

    id = game["id"]
    puts "#{min}-59 #{hour} * * * curl localhost:5678/game/#{id} #b1g"
    puts "* #{hour+1}-#{(hour + 2)%24} * * * curl localhost:5678/game/#{id} #b1g"
    puts "0-#{min} #{(hour+3)%24} * * * curl localhost:5678/game/#{id} #b1g"
  end
end

#*    *    *    *    *  command to be executed
#┬    ┬    ┬    ┬    ┬
#│    │    │    │    │
#│    │    │    │    │
#│    │    │    │    └───── day of week (0 - 7) (0 or 7 are Sunday, or use names)
#│    │    │    └────────── month (1 - 12)
#│    │    └─────────────── day of month (1 - 31)
#│    └──────────────────── hour (0 - 23)
#└───────────────────────── min (0 - 59)
