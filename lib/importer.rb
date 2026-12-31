require 'nokogiri'
require 'open-uri'
require 'json'
require 'date'

class Importer
  def game(id)
    box = {:final => false, :players => []}
    begin
      data = JSON.parse(open("https://site.api.espn.com/apis/site/v2/sports/basketball/mens-college-basketball/summary?event=#{id}", "User-Agent" => "Mozilla/5.0", ssl_verify_mode: OpenSSL::SSL::VERIFY_NONE).read)
      box[:final] = data["header"]["competitions"][0]["status"]["type"]["completed"]
      boxscore = "https://www.espn.com/mens-college-basketball/boxscore/_/gameId/#{id}"
      date = Date.parse(data["header"]["competitions"][0]["date"]).to_datetime.to_s.split('T').first

      data["boxscore"]["players"].each do |team|
        team["statistics"][0]["athletes"].each do |player|
          stats = player["stats"]
          if stats.length > 0
            threes = stats[3].split('-')
            free_throws = stats[4].split('-')
            box[:players] << {
              :id => player["athlete"]["id"],
              :points => stats[1].to_i,
              :threes => threes[0].to_i,
              :threes_attempted => threes[1].to_i,
              :rebounds => stats[5].to_i,
              :assists => stats[6].to_i,
              :steals => stats[8].to_i,
              :blocks => stats[9].to_i,
              :turnovers => stats[7].to_i,
              :fouls => stats[12].to_i,
              :fts => free_throws[0].to_i,
              :fts_attempted => free_throws[1].to_i,
              :boxscore => boxscore,
              :date => date
            }
          end
        end
      end
    rescue => e
      puts "Caught exception finding points for game #{id}: #{e}"
    end
    box
  end

  def players_on_team(team_id)
    players = []
    begin
      data = JSON.parse(open("https://site.api.espn.com/apis/site/v2/sports/basketball/mens-college-basketball/teams/#{team_id}/roster", "User-Agent" => "Mozilla/5.0", ssl_verify_mode: OpenSSL::SSL::VERIFY_NONE).read)
      teamname = data["team"]["displayName"]
      data["athletes"].each do |ath|
        players << {:id => ath["id"], :name => ath["displayName"], :team => teamname}
      end
    rescue => e
      puts "Caught exception finding all the players for #{team_id}: #{e}"
    end
    players
  end
end

