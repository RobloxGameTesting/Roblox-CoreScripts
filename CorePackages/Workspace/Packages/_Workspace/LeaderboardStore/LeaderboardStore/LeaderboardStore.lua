local RobloxReplicatedStorage = game:GetService("RobloxReplicatedStorage")

local parent = script.Parent
local parent2 = parent.Parent

local Signals = require(parent2.Signals)

local CoreScriptsRoactCommon = require(parent2.CoreScriptsRoactCommon)
local createSignalMap = CoreScriptsRoactCommon.Utilities.createSignalMap
local sortTableByValue = CoreScriptsRoactCommon.Utilities.sortTableByValue

local createPlayerStore = require(script.Parent.createPlayerStore)
local createTeamStore = require(script.Parent.createTeamStore)
local LeaderboardStoreTypes = require(script.Parent.LeaderboardStoreTypes)

local LeaderboardStore = ({})
LeaderboardStore.__index = LeaderboardStore

function LeaderboardStore.new(teamsService, playersService)
	local self = setmetatable({ _leaderboardConnections = {} }, LeaderboardStore)

	self._teamStores = {}
	self._playerStores = {}

	self._teamsService = teamsService
	self._playersService = playersService

	self._getServerAddOrder, self._setServerAddOrder = Signals.createSignal({})
	self._serverAddOrderConnection = {}
	self._serverInstanceAddedConnection = nil
	self._serverAddOrderEffectCleanup = nil
	self._gameStatMetadata = {}

	self._topGameStatsOrder = createSignalMap()
	self._topGameStatsOrderSetter = {}
	self._topGameStatSortOrder = {}

	self._gameStatsUsage = {}

	self._virtualTeamList = createSignalMap()

	self._teamStores.Neutral = createTeamStore("Neutral", teamsService)

	local neutral = self._teamStores.Neutral
	self._virtualTeamList.setData("Neutral", {
		name = neutral.getName,
		color = neutral.getColor,
		order = neutral.getOrder,
		stats = neutral.getStats,
		players = neutral.getPlayers,
	}, false)

	self:_connectPlayers()
	self:_connectTeams()
	self:_updateServerAddOrder()

	return self
end

function LeaderboardStore:destroy()
	for _, connection in pairs(self._serverAddOrderConnection) do
		if connection.Disconnect then
			connection:Disconnect()
		end
	end
	self._serverAddOrderConnection = {}
	if self._serverAddOrderEffectCleanup then
		self._serverAddOrderEffectCleanup()
	end
	if self._serverInstanceAddedConnection then
		self._serverInstanceAddedConnection:Disconnect()
	end
	self._serverInstanceAddedConnection = nil

	for _, leaderboardConnection in pairs(self._leaderboardConnections) do
		if leaderboardConnection.Disconnect then
			leaderboardConnection:Disconnect()
		end
	end

	self._leaderboardConnections = {}

	for _, teamStore in pairs(self._teamStores) do
		teamStore.destroy()
	end
	self._teamStores = {}

	for _, playerStore in pairs(self._playerStores) do
		playerStore.destroy()
	end
	self._playerStores = {}
end

function LeaderboardStore:getGameStatsList()
	return self._topGameStatsOrder
end

function LeaderboardStore:getTeamList()
	return self._virtualTeamList
end

function LeaderboardStore:getTeamPlayerList(key, _)
	local teamStore = self._teamStores[key]
	if not teamStore then
		return createSignalMap()
	end

	return teamStore.getPlayers
end

function LeaderboardStore:getPlayerEntry(key, _)
	local playerStore = self._playerStores[key]
	if not playerStore then
		return nil
	end

	return playerStore.getPlayerEntry()
end

function LeaderboardStore:_updateTeamStats(key, p: string)
	local teamStore = self._teamStores[key]
	if teamStore then
		teamStore.updateStat(p, function(key, p, p2)
			local playerStore = self._playerStores[key]
			if playerStore then
				return playerStore.getStatValue(p, p2)
			end
			return nil
		end)
	end
end

function LeaderboardStore:_removeTeamStats(key, p: string)
	local teamStore = self._teamStores[key]
	if teamStore then
		teamStore.removeStat(p)
	end
end

function LeaderboardStore:_updateAllTeamStats(p: string)
	for k, _ in pairs(self._teamStores) do
		self:_updateTeamStats(k, p)
	end
end

function LeaderboardStore:_removeAllTeamStats(p: string)
	for k, _ in pairs(self._teamStores) do
		self:_removeTeamStats(k, p)
	end
end

function LeaderboardStore:_shouldSortPlayers(_, key: string?): boolean
	if not key then
		return true
	end

	if
		key == self._topGameStatSortOrder[1]
		and self._gameStatMetadata[key]
		and self._gameStatMetadata[key].isNumber
	then
		return true
	end

	if self._gameStatMetadata[key] and self._gameStatMetadata[key].priority == math.huge then
		return true
	end

	if not self._topGameStatSortOrder[1] and self._gameStatMetadata[key] and self._gameStatMetadata[key].isNumber then
		return true
	end

	return false
end

function LeaderboardStore:_sortPlayers(key, p: string?)
	if not self:_shouldSortPlayers(key, p) then
		return
	end

	local teamStore = self._teamStores[key]
	if not teamStore then
		return
	end

	local getPlayers = teamStore.getPlayers
	local getAllData = getPlayers.getAllData
	local allData = getAllData(false)

	local sortedTable = sortTableByValue(allData, self:_compareStatsValue(self._topGameStatSortOrder))

	for order, sorted in ipairs(sortedTable) do
		local key2 = sorted.key
		local playerStore = self._playerStores[key2]
		if playerStore then
			playerStore.setOrder(order)
		end
	end
end

function LeaderboardStore:_compareStatsValue(topGameStatSortOrder)
	return function(a, b)
		local item = topGameStatSortOrder[1]
		if item then
			local playerStore = self._playerStores[a.key]
			local playerStore2 = self._playerStores[b.key]

			if not playerStore then
				return false
			end
			if not playerStore2 then
				return true
			end

			local playerEntry = playerStore.getPlayerEntry()
			local data = playerEntry.stats.getData(item, false)
			if data == nil then
				return false
			end
			local playerEntry2 = playerStore2.getPlayerEntry()
			local data2 = playerEntry2.stats.getData(item, false)
			if data2 == nil then
				return true
			end
			local result = data(false)
			local result2 = data2(false)
			if typeof(result) == typeof(result2) and result ~= result2 then
				return self:_compareRawStatsValue(result, result2)
			end
		end

		return a.key.DisplayName:lower() < b.key.DisplayName:lower()
	end
end

function LeaderboardStore:_compareRawStatsValue(p, p2): boolean
	if p ~= nil and p2 ~= nil then
		return p > p2
	end
	return p2 ~= nil
end

local function isGameStatValidNumber(instance): boolean -- 1 equivalent call inferred from this helper
	return instance:IsA("NumberValue")
		or instance:IsA("IntValue")
		or instance:IsA("DoubleConstrainedValue")
		or instance:IsA("IntConstrainedValue")
end

local function compareGameStats(a, b): boolean
	if a.value.priority == nil and b.value.priority == nil then
		return true
	end
	if a.value.priority == nil then
		return b.value.priority < 0
	end
	if b.value.priority == nil then
		return a.value.priority > 0
	end
	return a.value.priority > b.value.priority
end

function LeaderboardStore:_updateGameStatsToShow()
	local dict = {}
	local sortedTable = sortTableByValue(self._gameStatMetadata, compareGameStats)

	self._topGameStatSortOrder = {}

	local count = 0
	for i, sorted in ipairs(sortedTable) do
		if count >= 4 then
			break
		end

		if not self._gameStatMetadata[sorted.key].isUsed then
			continue
		end

		local key = sorted.key
		dict[key] = i

		local data = self._topGameStatsOrder.getData(key, false)
		if data == nil then
			local signal, v = Signals.createSignal(i)
			self._topGameStatsOrder.setData(key, { order = signal }, false)
			self._topGameStatsOrderSetter[key] = v
		else
			self._topGameStatsOrderSetter[key](i)
		end

		table.insert(self._topGameStatSortOrder, key)

		count += 1
	end

	for k, _ in pairs(self._topGameStatsOrder.getAllData(false)) do
		if not dict[k] then
			self._topGameStatsOrder.removeData(k, false)
			self._topGameStatsOrderSetter[k] = nil
		end
	end
end

function LeaderboardStore:_updateGameStatOrder(instance, value: number?)
	local entry = self._gameStatMetadata[instance.Name]
	local priority = value or 0
	if entry then
		if value == nil then
			self._gameStatMetadata[instance.Name].hasPriority = false
		else
			self._gameStatMetadata[instance.Name].hasPriority = true
		end
	end
	local priority2 = entry.priority
	if priority2 ~= priority then
		self._gameStatMetadata[instance.Name].priority = priority
		self:_updateGameStatsToShow()
	end
end

function LeaderboardStore:_updateServerAddOrder()
	local order = RobloxReplicatedStorage:GetAttribute("LeaderstatsOrder") or {}
	RobloxReplicatedStorage:GetAttributeChangedSignal("LeaderstatsOrder"):Connect(function()
		order = RobloxReplicatedStorage:GetAttribute("LeaderstatsOrder") or {}
		self._setServerAddOrder(order)
	end)

	local HttpService = game:GetService("HttpService")

	local function decodeJSON(json: string)
		return HttpService:JSONDecode(json)
	end

	local function decodeAddOrder(p: string) -- 2 equivalent calls inferred from this helper
		local success, result = pcall(decodeJSON, p)
		return success and result or {}
	end

	self._serverInstanceAddedConnection = nil

	local function childAdded(child)
		if child.Name ~= "LeaderstatsOrder" then
			return
		end
		if self._serverInstanceAddedConnection then
			self._serverInstanceAddedConnection:Disconnect()
		end
		order = decodeAddOrder(child.Value) -- inferred equivalent call
		self._serverAddOrderConnection[child] = child.Changed:Connect(function(p)
			order = decodeAddOrder(p) -- inferred equivalent call
			self._setServerAddOrder(order)
		end)
	end

	self._serverInstanceAddedConnection = RobloxReplicatedStorage.ChildAdded:Connect(childAdded)

	for _, child in ipairs(RobloxReplicatedStorage:GetChildren()) do
		childAdded(child)
	end

	self._serverAddOrderEffectCleanup = Signals.createEffect(function(p)
		local serverAddOrder = self._getServerAddOrder(p)
		local flag = false
		for k, v in pairs(serverAddOrder) do
			if self._gameStatMetadata[k] and self._gameStatMetadata[k].hasPriority ~= true then
				self._gameStatMetadata[k].priority = v * -1
				flag = true
			end
		end

		if flag then
			self:_updateGameStatsToShow()
		end
	end)
end

function LeaderboardStore:_updateGameStatPriority(instance)
	local value

	local priority = instance:FindFirstChild("Priority")
	if priority and (priority:IsA("IntValue") or priority:IsA("NumberValue")) then
		value = priority.Value
	end

	local isPrimary = instance:FindFirstChild("IsPrimary")
	if isPrimary then
		if isPrimary:IsA("BoolValue") then
			if isPrimary.Value then value = math.huge end
		else
			value = math.huge
		end
	end

	self:_updateGameStatOrder(instance, value)
end

function LeaderboardStore:_addGameStat(instance)
	local entry = self._gameStatMetadata[instance.Name]
	if entry == nil then
		self._gameStatMetadata[instance.Name] = {}
	end
	self._gameStatMetadata[instance.Name].isNumber = isGameStatValidNumber(instance) -- inferred equivalent call
	self:_updateGameStatPriority(instance)
	if not self._gameStatMetadata[instance.Name].isUsed then
		self._gameStatMetadata[instance.Name].isUsed = true
		self:_updateGameStatsToShow()
	end

	self._gameStatsUsage[instance.Name] =
		if self._gameStatsUsage[instance.Name] then self._gameStatsUsage[instance.Name] + 1 else 1

	self:_updateAllTeamStats(instance.Name)
end

function LeaderboardStore:_removeGameStat(instance)
	self._gameStatsUsage[instance.Name] =
		if self._gameStatsUsage[instance.Name] then self._gameStatsUsage[instance.Name] - 1 else 0

	if self._gameStatsUsage[instance.Name] <= 0 then
		self._gameStatsUsage[instance.Name] = nil
		self._topGameStatsOrder.removeData(instance.Name, false)
		self._topGameStatsOrderSetter[instance.Name] = nil
		self._gameStatMetadata[instance.Name] = nil
		self:_updateGameStatsToShow()

		self:_updateAllTeamStats(instance.Name)
	else
		self:_updateGameStatPriority(instance)
	end
end

function LeaderboardStore:_checkGameStatsExist()
	local dict = {}
	for k, _ in self._gameStatMetadata do
		dict[k] = false
	end

	for instance, _ in self._playerStores do
		local leaderstats = instance:FindFirstChild("leaderstats")
		if leaderstats then
			for childName, _ in dict do
				if leaderstats:FindFirstChild(childName) then
					dict[childName] = true
				end
			end
		end
	end

	for k, v in dict do
		if not v then
			self._gameStatsUsage[k] = nil
			self._topGameStatsOrder.removeData(k, false)
			self._topGameStatsOrderSetter[k] = nil
			self._gameStatMetadata[k] = nil
			self:_updateGameStatsToShow()
			self:_updateAllTeamStats(k)
		end
	end
end

function LeaderboardStore:_createPlayerStore(player)
	return createPlayerStore(player, function(instance)
		self:_addGameStat(instance)
	end, function(instance)
		self:_removeGameStat(instance)
	end, function(a, b)
		self:_updateTeamStats(a, b)
	end, function(a, b)
		self:_sortPlayers(a, b)
	end, function()
		self:_checkGameStatsExist()
	end)
end

function LeaderboardStore:_createTeamStore(key)
	return createTeamStore(key, self._teamsService)
end

function LeaderboardStore:_getOrCreateTeamStore(key)
	local teamStore = self._teamStores[key]
	if not teamStore then
		teamStore = self:_createTeamStore(key)
		self._teamStores[key] = teamStore

		if key ~= "Neutral" then
			self._virtualTeamList.setData(key, {
				name = teamStore.getName,
				color = teamStore.getColor,
				order = teamStore.getOrder,
				stats = teamStore.getStats,
				players = teamStore.getPlayers,
			}, false)
		end
	end
	return teamStore
end

function LeaderboardStore:_addPlayerStore(player)
	if self._playerStores[player] then
		return
	end

	local team = if player.Team then player.Team else "Neutral"
	local teamStore = self:_getOrCreateTeamStore(team)
	teamStore.addPlayer(player)

	local playerStore = self:_createPlayerStore(player)
	self._playerStores[player] = playerStore

	self:_connectPlayerTeamChange(player)

	self:_sortPlayers(team)
end

function LeaderboardStore:_removePlayerStore(player)
	local playerStore = self._playerStores[player]
	if not playerStore then
		return
	end

	local team = playerStore.getTeam()
	local teamStore = self._teamStores[team]
	if teamStore then
		teamStore.removePlayer(player)
	end

	local text = "PlayerTeamChanged_" .. player.Name
	local leaderboardConnection = self._leaderboardConnections[text]
	if leaderboardConnection and leaderboardConnection.Disconnect then
		leaderboardConnection:Disconnect()
		self._leaderboardConnections[text] = nil
	end

	playerStore.destroy()
	self._playerStores[player] = nil

	self:_sortPlayers(team)
end

function LeaderboardStore:_connectPlayerTeamChange(player)
	local changedConnection = player.Changed:Connect(function(kind: string)
		if kind == "Team" then
			local playerStore = self._playerStores[player]
			if not playerStore then
				return
			end

			local team = playerStore.getTeam()
			local team2 = if player.Team then player.Team else "Neutral"

			local teamStore = self._teamStores[team]
			if teamStore then
				teamStore.removePlayer(player)
			end

			local teamStore2 = self:_getOrCreateTeamStore(team2)
			teamStore2.addPlayer(player)

			playerStore.setTeam(team2)

			self:_sortPlayers(team)
			self:_sortPlayers(team2)
		end
	end)

	self._leaderboardConnections["PlayerTeamChanged_" .. player.Name] = changedConnection
end

function LeaderboardStore:_addTeamStore(team)
	if self._teamStores[team] then
		return
	end

	local teamStore = self:_createTeamStore(team)
	self._teamStores[team] = teamStore

	self._virtualTeamList.setData(team, {
		name = teamStore.getName,
		color = teamStore.getColor,
		order = teamStore.getOrder,
		stats = teamStore.getStats,
		players = teamStore.getPlayers,
	}, false)
end

function LeaderboardStore:_removeTeamStore(team)
	local teamStore = self._teamStores[team]
	if not teamStore then
		return
	end

	local teamStore2 = self:_getOrCreateTeamStore("Neutral")
	local getAllData = teamStore.getPlayers.getAllData
	local allData = getAllData(false)

	for k, _ in pairs(allData) do
		teamStore.removePlayer(k)
		teamStore2.addPlayer(k)

		local playerStore = self._playerStores[k]
		if playerStore then
			playerStore.setTeam("Neutral")
		end
	end

	teamStore.destroy()
	self._teamStores[team] = nil

	self._virtualTeamList.removeData(team, false)
end

function LeaderboardStore:_connectTeams()
	local childAddedConnection = self._teamsService.ChildAdded:Connect(function(team)
		if team:IsA("Team") then
			self:_addTeamStore(team)
		end
	end)
	self._leaderboardConnections.TeamAdded = childAddedConnection

	local childRemovedConnection = self._teamsService.ChildRemoved:Connect(function(team)
		if team:IsA("Team") then
			self:_removeTeamStore(team)
		end
	end)
	self._leaderboardConnections.TeamRemoved = childRemovedConnection

	for _, team in pairs(self._teamsService:GetTeams()) do
		self:_addTeamStore(team)
	end
end

function LeaderboardStore:_connectPlayers()
	local playerAddedConnection = self._playersService.PlayerAdded:Connect(function(player)
		self:_addPlayerStore(player)
	end)
	self._leaderboardConnections.PlayerAdded = playerAddedConnection

	local playerRemovingConnection = self._playersService.PlayerRemoving:Connect(function(player)
		self:_removePlayerStore(player)
	end)
	self._leaderboardConnections.PlayerRemoving = playerRemovingConnection

	for _, player in pairs(self._playersService:GetPlayers()) do
		self:_addPlayerStore(player)
	end
end

return LeaderboardStore