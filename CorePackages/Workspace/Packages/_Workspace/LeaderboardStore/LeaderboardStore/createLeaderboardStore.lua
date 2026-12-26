local parent = script.Parent

local parent2 = parent.Parent

local Signals = require(parent2.Signals)

local CoreScriptsRoactCommon = require(parent2.CoreScriptsRoactCommon)
local createSignalMap = CoreScriptsRoactCommon.Utilities.createSignalMap

local LeaderboardStoreTypes = require(parent.LeaderboardStoreTypes)

local LeaderboardStore = require(parent.LeaderboardStore)

local function createLeaderboardStore(a, b)
	return function()
		local v = a or game:GetService("Teams")
		local v2 = b or game:GetService("Players")

		local leaderboardStore = LeaderboardStore.new(v, v2)
		return {
			getGameStatsList = function()
				if not leaderboardStore then
					return createSignalMap()
				end
				return leaderboardStore:getGameStatsList()
			end,
			getTeamList = function()
				if not leaderboardStore then
					return createSignalMap()
				end
				return leaderboardStore:getTeamList()
			end,
			getTeamPlayerList = function(self, b)
				if not leaderboardStore then
					return createSignalMap()
				end
				return leaderboardStore:getTeamPlayerList(self, b)
			end,
			getPlayerEntry = function(a, b)
				if not leaderboardStore then
					return nil
				end
				return (leaderboardStore:getPlayerEntry(a, b))
			end,

			cleanUp = function()
				leaderboardStore:destroy()
				leaderboardStore = nil
			end,
		}
	end
end

return createLeaderboardStore