local CorePackages = game:GetService("CorePackages")

local Cryo = require(CorePackages.Packages.Cryo)

local Actions = script.Parent.Parent.Actions
local AddPlayer = require(Actions.AddPlayer)
local RemovePlayer = require(Actions.RemovePlayer)
local SetPlayerLeaderstat = require(Actions.SetPlayerLeaderstat)

local function createKey(player, name, playerStats)
	local entry
	if name ~= nil and playerStats ~= nil and playerStats[player.UserId] ~= nil then
		entry = playerStats[player.UserId][name]
	end

	return {
		name = player.DisplayName:upper(),
		stat = entry and tonumber(entry) or entry,
	}
end

local function PlayerKeys(player, p, data)
	local name = data.gameStats[1] and data.gameStats[1].name or nil

	if not player or name ~= player.primaryStat then
		local keys = {}
		for _, player2 in pairs(data.players) do
			keys[player2] = createKey(player2, name, data.playerStats)
		end

		return {
			primaryStat = name,
			keys = keys,
		}
	end

	if p.type == AddPlayer.name or p.type == SetPlayerLeaderstat.name then
		return {
			primaryStat = name,
			keys = Cryo.Dictionary.join(player.keys, {
				[p.player] = createKey(p.player, name, data.playerStats),
			}),
		}
	elseif p.type == RemovePlayer.name then
		return {
			primaryStat = name,
			keys = Cryo.Dictionary.join(player.keys, { [p.player] = Cryo.None }),
		}
	end

	return player
end

return PlayerKeys