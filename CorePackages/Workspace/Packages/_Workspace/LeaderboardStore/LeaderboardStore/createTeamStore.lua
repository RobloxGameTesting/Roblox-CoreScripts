local parent = script.Parent
local parent2 = parent.Parent

local Signals = require(parent2.Signals)

local CoreScriptsRoactCommon = require(parent2.CoreScriptsRoactCommon)
local createSignalMap = CoreScriptsRoactCommon.Utilities.createSignalMap

local LeaderboardStoreTypes = require(script.Parent.LeaderboardStoreTypes)

local function createTeamStore(data, _)
	local connections = {}

	local signalMap = createSignalMap()
	local signalMap2 = createSignalMap()

	local dict = {}
	local signal, signal2, signal3

	if data == "Neutral" then
		signal = Signals.createSignal("Neutral")
		signal2 = Signals.createSignal(BrickColor.White().Color)
		signal3 = Signals.createSignal(1000)
	else
		local fn
		signal, fn = Signals.createSignal(data.Name)
		local fn2
		signal2, fn2 = Signals.createSignal(data.TeamColor.Color)
		local fn3
		signal3, fn3 = Signals.createSignal(data.ChildOrder)

		local changedConnection = data.Changed:Connect(function(kind: string)
			if kind == "Name" then
				fn(data.Name)
			elseif kind == "TeamColor" then
				fn2(data.TeamColor.Color)
			elseif kind == "ChildOrder" then
				fn3(data.ChildOrder)
			end
		end)
		connections.teamPropChanged = changedConnection
	end

	local function updateStat(key: string, callback) -- 1 equivalent call inferred from this helper
		local computed = Signals.createComputed(function(p)
			local v
			local allData = signalMap2.getAllData(p)
			if typeof(allData) == "table" then
				for k, _ in pairs(allData) do
					local result = callback(k, key, p)
					if result and type(result) == "number" then
						if v then
							v += result
						else
							v = result
						end
					end
				end
			end
			return v
		end)
		signalMap.setData(key, computed, false)

		dict[key] = callback
	end

	local function updateAllStats() -- 2 equivalent calls inferred from this helper
		for k, callback in pairs(dict) do
			updateStat(k, callback) -- inferred equivalent call
		end
	end

	local function removeStat(key: string)
		signalMap.removeData(key, false)

		dict[key] = nil
	end

	local function addPlayer(player)
		signalMap2.setData(player, player.UserId, false)
		updateAllStats() -- inferred equivalent call
	end

	local function removePlayer(player)
		signalMap2.removeData(player, false)
		updateAllStats() -- inferred equivalent call
	end

	local function destroy()
		for _, connection in pairs(connections) do
			if connection.Disconnect then
				connection:Disconnect()
			end
		end
		connections = {}
		dict = {}
	end

	return {
		getName = signal,
		getColor = signal2,
		getOrder = signal3,
		getStats = signalMap,
		getPlayers = signalMap2,
		updateStat = updateStat,
		removeStat = removeStat,
		addPlayer = addPlayer,
		removePlayer = removePlayer,
		destroy = destroy,
	}
end

return createTeamStore