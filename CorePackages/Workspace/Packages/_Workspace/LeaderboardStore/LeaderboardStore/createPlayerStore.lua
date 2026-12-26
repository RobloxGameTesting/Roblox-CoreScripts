local parent = script.Parent
local parent2 = parent.Parent

local Signals = require(parent2.Signals)

local CoreScriptsRoactCommon = require(parent2.CoreScriptsRoactCommon)
local createSignalMap = CoreScriptsRoactCommon.Utilities.createSignalMap

local createRBXEventSignal = require(script.Parent.createRBXEventSignal)
local isValidStat = require(script.Parent.isValidStat)
local getScoreValue = require(script.Parent.getScoreValue)
local LeaderboardStoreTypes = require(script.Parent.LeaderboardStoreTypes)

local _ = {
	PlayerChildAdded = "PlayerChildAdded",
	PlayerChildRemoved = "PlayerChildRemoved",
	LeaderstatNameChanged = "LeaderstatNameChanged",
	StatChanged = "StatChanged",
	StatChildAdded = "StatChildAdded",
	StatChildRemoved = "StatChildRemoved",
}

local function createPlayerStore(instance, callback, callback2, callback3, callback4, callback5)
	local connections = {}
	local connections2 = {}

	local signal, fn = Signals.createSignal(0)
	local signalMap = createSignalMap()
	local team = "Neutral"
	local playerEntry = {
		order = signal,
		stats = signalMap,
	}

	local function getPlayerTeam() -- 1 equivalent call inferred from this helper
		local team = instance.Team
		return team or "Neutral"
	end

	local function addStatConnection(name: string, key: string, value) -- 3 equivalent calls inferred from this helper
		if connections2[name] == nil then
			connections2[name] = {}
		end
		connections2[name][key] = value
	end

	local function _removeStatConnection(key: string, key2: string)
		local connection = connections2[key]
		if connection == nil then
			return
		end

		local connection2 = connection[key2]
		if connection2 then
			if connection2.Disconnect then
				connection2:Disconnect()
			end
			connection[key2] = nil
		end
	end

	local function onStatAdded(child)
		local value = child.Value
		local rbxEventSignal, connection = createRBXEventSignal(child.Changed, value)
		local computed = Signals.createComputed(function(p)
			return getScoreValue(rbxEventSignal(p))
		end)

		callback(child)

		signalMap.setData(child.Name, computed, false)

		local effect = Signals.createEffect(function(p)
			computed(p)
			callback3(team, child.Name)
			callback4(team, child.Name)
		end)

		addStatConnection(child.Name, "StatChanged", { -- inferred equivalent call
			Disconnect = function()
				effect()
				connection:Disconnect()
			end,
		})

		local childAddedConnection = child.ChildAdded:Connect(function()
			callback(child)
		end)
		addStatConnection(child.Name, "StatChildAdded", childAddedConnection) -- inferred equivalent call

		local childRemovedConnection = child.ChildRemoved:Connect(function()
			callback(child)
		end)
		addStatConnection(child.Name, "StatChildRemoved", childRemovedConnection) -- inferred equivalent call
	end

	local function onStatRemoved(child)
		local connection = connections2[child.Name]
		if connection == nil then
			return
		end

		for _, connection2 in pairs(connection) do
			if connection2.Disconnect then
				connection2:Disconnect()
			end
		end
		connections2[child.Name] = nil
		signalMap.removeData(child.Name, false)
		callback2(child)
	end

	local function leaderstatsAdded(instance)
		local childAddedConnection = instance.ChildAdded:Connect(function(child)
			if isValidStat(child) then
				onStatAdded(child)
			end
		end)
		connections.leaderstatsChildAdded = childAddedConnection

		local childRemovedConnection = instance.ChildRemoved:Connect(function(child)
			if isValidStat(child) then
				onStatRemoved(child)
			end
		end)
		connections.leaderstatsChildRemoved = childRemovedConnection

		local children = instance:GetChildren()
		for _, child in ipairs(children) do
			if isValidStat(child) then
				onStatAdded(child)
			end
		end
	end

	local function onPlayerChildAdded(instance)
		local isLeaderstats = instance.Name == "leaderstats"
		local isValueBase = instance:IsA("ValueBase") or instance:IsA("Folder") or instance:IsA("Model")
		if not isLeaderstats and not isValueBase then
			return
		end

		local changedConnection = instance.Changed:Connect(function(kind)
			if kind == "Name" and instance.Name == "leaderstats" then
				leaderstatsAdded(instance)
			end
		end)
		connections.LeaderstatNameChanged = changedConnection

		if instance.Name == "leaderstats" then
			leaderstatsAdded(instance)
		end
	end

	local function onPlayerChildRemoved(child)
		if child.Name == "leaderstats" then
			local children = child:GetChildren()
			for _, child2 in ipairs(children) do
				if isValidStat(child2) then
					onStatRemoved(child2)
				end
			end

			callback5()
		end
		callback4(team)
	end

	local function connectPlayerEvents()
		local childAddedConnection = instance.ChildAdded:Connect(function(child)
			onPlayerChildAdded(child)
		end)
		connections.PlayerChildAdded = childAddedConnection

		local childRemovedConnection = instance.ChildRemoved:Connect(function(child)
			onPlayerChildRemoved(child)
		end)
		connections.PlayerChildRemoved = childRemovedConnection

		local leaderstats = instance:FindFirstChild("leaderstats")
		if leaderstats then
			leaderstatsAdded(leaderstats)
		else
			for _, child in ipairs(instance:GetChildren()) do
				onPlayerChildAdded(child)
			end
		end
	end

	team = getPlayerTeam() -- inferred equivalent call

	connectPlayerEvents()

	local function getStatValue(p: string, p2)
		local data = signalMap.getData(p, false)
		if data then
			return data(p2)
		end
		return nil
	end

	local function setOrder(order: number)
		fn(order)
	end

	local function setTeam(team2)
		team = team2
	end

	local function destroy()
		for _, connection in pairs(connections2) do
			for _, connection2 in pairs(connection) do
				if connection2.Disconnect then
					connection2:Disconnect()
				end
			end
		end
		connections2 = {}

		for _, connection in pairs(connections) do
			if connection.Disconnect then
				connection:Disconnect()
			end
		end
		connections = {}
	end

	return {
		getPlayer = function()
			return instance
		end,
		getPlayerEntry = function()
			return playerEntry
		end,
		getStatValue = getStatValue,
		getTeam = function()
			return team
		end,

		setOrder = setOrder,
		setTeam = setTeam,
		destroy = destroy,
	}
end

return createPlayerStore