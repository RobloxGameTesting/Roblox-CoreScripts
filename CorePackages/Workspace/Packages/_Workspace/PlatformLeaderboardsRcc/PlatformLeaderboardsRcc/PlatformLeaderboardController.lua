local Players = game:GetService("Players")
local RobloxReplicatedStorage = game:GetService("RobloxReplicatedStorage")

local parent = script.Parent
local parent2 = parent.Parent

local PlatformLeaderboardTypes = require(parent.PlatformLeaderboardTypes)
local PlatformLeaderboardCache = require(parent.PlatformLeaderboardCache)
local PlatformLeaderboardConfigService = require(parent.PlatformLeaderboardConfigService)
local SharedFlags = require(parent2.SharedFlags)

local EventType = PlatformLeaderboardTypes.EventType
local LeaderboardType = PlatformLeaderboardTypes.LeaderboardType
local RemoteEventName = PlatformLeaderboardTypes.RemoteEventName

local defineFastInt = game:DefineFastInt("PlatformLeaderboardTabEventRateLimit", 20)

local defineFastInt2 = game:DefineFastInt("PlatformLeaderboardTabEventRateWindowSeconds", 10)
local FFlagPlatformLeaderboardDebugLogging = SharedFlags.FFlagPlatformLeaderboardDebugLogging

local PlatformLeaderboardController = {}
PlatformLeaderboardController.__index = PlatformLeaderboardController

function PlatformLeaderboardController.new(configService, fetcher)
	return setmetatable({
		_configService = configService,
		_fetcher = fetcher,
		_cache = nil,
		_pushEvent = nil,
		_conns = {},
		_playerTabs = {},
		_rateLimits = {},
	}, PlatformLeaderboardController)
end

function PlatformLeaderboardController:_onConfigChanged(p, config)
	self:_pushToAll({ type = EventType.ConfigUpdate, config = config })

	if not config then
		if self._cache then
			self._cache:teardown()
			self._cache = nil
		end
		table.clear(self._playerTabs)
		return
	end

	if not self._cache then
		self:_initializeCache(config)
	elseif p then
		local flag = p.leaderboardId == config.leaderboardId
		self._cache:forceRefresh(config, not flag)
	end
end

function PlatformLeaderboardController:_initializeCache(config)
	self._cache = PlatformLeaderboardCache.new(self._fetcher, config)
	local cache = self._cache

	table.insert(
		self._conns,
		cache:onGlobalUpdated(function(data, p)
			self:_pushToGlobalViewers({ type = EventType.GlobalLeaderboardData, data = data })
			if p then
				self._configService:updateConfig(p)
			end
		end)
	)

	table.insert(
		self._conns,
		cache:onFriendsUpdated(function(userId: number, data, p)
			local player = Players:GetPlayerByUserId(userId)
			if player then
				self:_pushToPlayer(player, { type = EventType.FriendsLeaderboardData, userId = userId, data = data })
			end
			if p then
				self._configService:updateConfig(p)
			end
		end)
	)

	table.insert(
		self._conns,
		cache:onUserScoreUpdated(function(userId: number, entry)
			local player = Players:GetPlayerByUserId(userId)
			if player then
				self:_pushToPlayer(player, { type = EventType.UserScore, userId = userId, entry = entry })
			end
		end)
	)
end

function PlatformLeaderboardController:initialize()
	self._pushEvent = Instance.new("RemoteEvent")
	self._pushEvent.Name = RemoteEventName.Push
	self._pushEvent.Parent = RobloxReplicatedStorage

	local remoteEvent = Instance.new("RemoteEvent")
	remoteEvent.Name = RemoteEventName.TabOpened
	remoteEvent.Parent = RobloxReplicatedStorage

	local remoteEvent2 = Instance.new("RemoteEvent")
	remoteEvent2.Name = RemoteEventName.TabClosed
	remoteEvent2.Parent = RobloxReplicatedStorage

	self._pushEvent.OnServerEvent:Connect(function() end)

	local config = self._configService:getConfig()
	if config then
		self:_initializeCache(config)
	end

	table.insert(
		self._conns,
		self._configService:onConfigChanged(function(p, config)
			self:_onConfigChanged(p, config)
		end)
	)

	self:_pushToAll({
		type = EventType.ConfigUpdate,
		config = self._configService:getConfig(),
	})

	table.insert(
		self._conns,
		remoteEvent.OnServerEvent:Connect(function(player, p)
			if self:_isRateLimited(player.UserId) then
				return
			end
			local result = self:_validateTabPayload(player, p)
			if result then
				self:_onTabOpened(player, result)
			end
		end)
	)

	table.insert(
		self._conns,
		remoteEvent2.OnServerEvent:Connect(function(player, p)
			if self:_isRateLimited(player.UserId) then
				return
			end
			local result = self:_validateTabPayload(player, p)
			if result then
				self:_onTabClosed(player, result)
			end
		end)
	)

	table.insert(
		self._conns,
		Players.PlayerAdded:Connect(function(player)
			task.defer(function()
				self:_pushToPlayer(player, {
					type = EventType.ConfigUpdate,
					config = self._configService:getConfig(),
				})
			end)
		end)
	)

	table.insert(
		self._conns,
		Players.PlayerRemoving:Connect(function(player)
			self:_removePlayerFromAllTabs(player.UserId)
		end)
	)
end

function PlatformLeaderboardController:_isRateLimited(userId: number): boolean
	local now = os.clock()
	local rateLimit = self._rateLimits[userId]
	if rateLimit == nil or now - rateLimit.windowStart >= defineFastInt2 then
		self._rateLimits[userId] = { windowStart = now, count = 1 }
		return false
	end
	if rateLimit.count >= defineFastInt then
		return true
	end
	rateLimit.count += 1
	return false
end

function PlatformLeaderboardController:_validateTabPayload(player, p)
	if typeof(p) ~= "table" then
		return nil
	end
	local tabType = p.tabType
	if typeof(tabType) ~= "string" then
		return nil
	end
	local userId = p.userId
	if userId ~= nil and userId ~= player.UserId then
		return nil
	end
	return { tabType = tabType }
end

function PlatformLeaderboardController:_removePlayerFromAllTabs(userId: number)
	if self._cache then
		self._cache:cleanupForUserId(userId)
	end
	self._playerTabs[userId] = nil
	self._rateLimits[userId] = nil
end

function PlatformLeaderboardController:_onTabOpened(player, p)
	local cache = self._cache
	if not cache then
		return
	end

	local playerTab = self._playerTabs[player.UserId] or {}
	self._playerTabs[player.UserId] = playerTab

	if p.tabType == LeaderboardType.Global then
		if not playerTab.global then
			playerTab.global = true
			cache:startGlobalRefresh(player.UserId)
			local globalData = cache:getGlobalData()
			if globalData then
				self:_pushToPlayer(player, { type = EventType.GlobalLeaderboardData, data = globalData })
			end
			local userScore = cache:getUserScore(player.UserId)
			if userScore then
				self:_pushToPlayer(player, { type = EventType.UserScore, userId = player.UserId, entry = userScore })
			end
		end
	elseif p.tabType == LeaderboardType.Friends then
		if not playerTab.friends then
			playerTab.friends = true
			cache:startFriendsRefresh(player.UserId)
			local friendsData = cache:getFriendsData(player.UserId)
			if friendsData then
				self:_pushToPlayer(player, {
					type = EventType.FriendsLeaderboardData,
					userId = player.UserId,
					data = friendsData,
				})
			end
		end
	elseif FFlagPlatformLeaderboardDebugLogging then
		warn("[PlatformLeaderboard] Unknown tabType:", p.tabType)
	end
end

function PlatformLeaderboardController:_onTabClosed(player, p)
	if not self._cache then
		return
	end
	local cache = self._cache
	local playerTab = self._playerTabs[player.UserId]

	if p.tabType == LeaderboardType.Global and playerTab and playerTab.global then
		playerTab.global = nil
		cache:stopGlobalRefresh(player.UserId)
	elseif p.tabType == LeaderboardType.Friends and playerTab and playerTab.friends then
		playerTab.friends = nil
		cache:stopFriendsRefresh(player.UserId)
	end
end

function PlatformLeaderboardController:_pushToAll(p)
	if self._pushEvent then
		self._pushEvent:FireAllClients(p)
	end
end

function PlatformLeaderboardController:_pushToGlobalViewers(p)
	if not self._pushEvent then
		return
	end
	for _, player in Players:GetPlayers() do
		local playerTab = self._playerTabs[player.UserId]
		if playerTab and playerTab.global then
			self._pushEvent:FireClient(player, p)
		end
	end
end

function PlatformLeaderboardController:_pushToPlayer(player, p)
	if self._pushEvent then
		self._pushEvent:FireClient(player, p)
	end
end

function PlatformLeaderboardController:destroy()
	for _, conn in self._conns do
		if typeof(conn) == "table" and conn.disconnect then
			conn:disconnect()
		elseif typeof(conn) == "RBXScriptConnection" then
			conn:Disconnect()
		end
	end
	table.clear(self._conns)
	self._configService:teardown()
	if self._cache then
		self._cache:destroy()
	end
	if self._pushEvent then
		self._pushEvent:Destroy()
	end
end

return PlatformLeaderboardController