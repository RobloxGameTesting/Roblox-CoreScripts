local parent = script.Parent
local parent2 = parent.Parent

local AppCommonLib = require(parent2.AppCommonLib)
local Signal = AppCommonLib.Signal

local PlatformLeaderboardTypes = require(parent.PlatformLeaderboardTypes)

local defineFastInt = game:DefineFastInt("PlatformLeaderboardGlobalIntervalSeconds", 180)
local max = game:DefineFastInt("PlatformLeaderboardGlobalJitterSeconds", 30)

local defineFastInt2 = game:DefineFastInt("PlatformLeaderboardFriendsIntervalSeconds", 180)
local max2 = game:DefineFastInt("PlatformLeaderboardFriendsJitterSeconds", 30)

local PlatformLeaderboardCache = {}
PlatformLeaderboardCache.__index = PlatformLeaderboardCache

local task = task

function PlatformLeaderboardCache.new(fetcher, config, scheduler)
	return setmetatable({
		_fetcher = fetcher,
		_config = config,
		_globalData = nil,
		_globalEntriesByUserId = {},
		_friendsData = {},
		_userScoreEntries = {},
		_globalTimer = nil,
		_currentlyActiveGlobalLeaderboardViewersByUserId = {},
		_friendsTimer = nil,
		_currentFriendsLeaderboardViewersById = {},
		_scheduler = scheduler or task,
		_globalUpdated = Signal.new(),
		_friendsUpdated = Signal.new(),
		_userScoreUpdated = Signal.new(),
	}, PlatformLeaderboardCache)
end

function PlatformLeaderboardCache:onGlobalUpdated(onGlobalUpdated)
	return self._globalUpdated:connect(onGlobalUpdated)
end

function PlatformLeaderboardCache:onFriendsUpdated(onFriendsUpdated)
	return self._friendsUpdated:connect(onFriendsUpdated)
end

function PlatformLeaderboardCache:onUserScoreUpdated(onUserScoreUpdated)
	return self._userScoreUpdated:connect(onUserScoreUpdated)
end

function PlatformLeaderboardCache:getGlobalData()
	return self._globalData
end

function PlatformLeaderboardCache:getFriendsData(key: number)
	return self._friendsData[key]
end

function PlatformLeaderboardCache:getUserScore(key: number)
	return self._userScoreEntries[key]
end

function PlatformLeaderboardCache:_rebuildGlobalIndex()
	table.clear(self._globalEntriesByUserId)
	if not self._globalData then
		return
	end
	for _, entry in self._globalData.entries do
		self._globalEntriesByUserId[entry.userId] = entry
	end
end

function PlatformLeaderboardCache:resolveRankFromCache(key: number)
	local globalEntry = self._globalEntriesByUserId[key]
	return if globalEntry then globalEntry.rank else nil
end

function PlatformLeaderboardCache:_resolveEntryFromGlobalLeaderboard(key: number)
	return self._globalEntriesByUserId[key]
end

function PlatformLeaderboardCache:_fetchUserScoreForUser(key: number)
	if self._userScoreEntries[key] then
		self._userScoreUpdated:fire(key, self._userScoreEntries[key])
		return
	end

	local entryFromGlobalLeaderboard = self:_resolveEntryFromGlobalLeaderboard(key)
	if entryFromGlobalLeaderboard then
		self._userScoreEntries[key] = entryFromGlobalLeaderboard
		self._userScoreUpdated:fire(key, entryFromGlobalLeaderboard)
		return
	end

	local success, result, userScoreEntry = pcall(self._fetcher.fetchUserScore, self._config.leaderboardId, key)
	if success and result then
		self._userScoreEntries[key] = userScoreEntry
		self._userScoreUpdated:fire(key, userScoreEntry)
	end
end

function PlatformLeaderboardCache:_resolveUserScoresParallel()
	table.clear(self._userScoreEntries)
	for k in self._currentlyActiveGlobalLeaderboardViewersByUserId do
		self._scheduler.spawn(function()
			self:_fetchUserScoreForUser(k)
		end)
	end
end

function PlatformLeaderboardCache:_fetchFriendsLeaderboardForUser(key: number)
	local success, result, v = pcall(self._fetcher.fetchFriendsLeaderboard, self._config.leaderboardId, key)

	if success and result and v then
		local v2 = { entries = v.entries, lastRefreshedAt = os.time() }
		self._friendsData[key] = v2
		self._friendsUpdated:fire(key, v2, v.config)
	end
end

function PlatformLeaderboardCache:startGlobalRefresh(key: number)
	local currentlyActiveGlobalLeaderboardViewer = self._currentlyActiveGlobalLeaderboardViewersByUserId[key]
	self._currentlyActiveGlobalLeaderboardViewersByUserId[key] = true
	if self._globalTimer then
		if not currentlyActiveGlobalLeaderboardViewer then
			self:_fetchUserScoreForUser(key)
		end
		return
	end

	local globalTimer
	local function loop()
		repeat
			local success, result, v = pcall(self._fetcher.fetchGlobalLeaderboard, self._config.leaderboardId)

			if success and result and v then
				local globalData = { entries = v.entries, lastRefreshedAt = os.time() }
				self._globalData = globalData
				self:_rebuildGlobalIndex()
				self._globalUpdated:fire(globalData, v.config)
			end
			self:_resolveUserScoresParallel()

			local randomValue = math.random(-max, max)
			self._scheduler.wait(math.max(1, defineFastInt + randomValue))
		until self._globalTimer ~= globalTimer
	end

	globalTimer = self._scheduler.defer(function()
		local success = pcall(loop)
		if not success and self._globalTimer == globalTimer then
			self._globalTimer = nil
		end
	end)
	self._globalTimer = globalTimer
end

function PlatformLeaderboardCache:stopGlobalRefresh(key: number)
	self._currentlyActiveGlobalLeaderboardViewersByUserId[key] = nil
	self._userScoreEntries[key] = nil
	if next(self._currentlyActiveGlobalLeaderboardViewersByUserId) then
		return
	end

	if self._globalTimer then
		pcall(self._scheduler.cancel, self._globalTimer)
		self._globalTimer = nil
	end
	self._globalData = nil
	table.clear(self._globalEntriesByUserId)
end

function PlatformLeaderboardCache:startFriendsRefresh(key: number)
	self._currentFriendsLeaderboardViewersById[key] = true
	if self._friendsTimer then
		if not self._friendsData[key] then
			self:_fetchFriendsLeaderboardForUser(key)
		end
		return
	end

	local friendsTimer

	local first = true
	local function loop()
		repeat
			table.clear(self._friendsData)
			for k in self._currentFriendsLeaderboardViewersById do
				local randomValue = if first then 0 else math.random(0, max2)
				self._scheduler.spawn(function()
					self._scheduler.wait(randomValue)
					if self._currentFriendsLeaderboardViewersById[k] then
						self:_fetchFriendsLeaderboardForUser(k)
					end
				end)
			end
			first = false

			self._scheduler.wait(math.max(1, defineFastInt2))
		until self._friendsTimer ~= friendsTimer
	end

	friendsTimer = self._scheduler.defer(function()
		local success = pcall(loop)
		if not success and self._friendsTimer == friendsTimer then
			self._friendsTimer = nil
		end
	end)
	self._friendsTimer = friendsTimer
end

function PlatformLeaderboardCache:stopFriendsRefresh(key: number)
	self._currentFriendsLeaderboardViewersById[key] = nil
	if next(self._currentFriendsLeaderboardViewersById) then
		return
	end

	if self._friendsTimer then
		pcall(self._scheduler.cancel, self._friendsTimer)
		self._friendsTimer = nil
	end
end

function PlatformLeaderboardCache:forceRefresh(config, flag: boolean)
	self._config = config

	if flag then
		self._globalData = nil
		table.clear(self._globalEntriesByUserId)
		table.clear(self._friendsData)
		table.clear(self._userScoreEntries)
	end

	local key = next(self._currentlyActiveGlobalLeaderboardViewersByUserId)
	if self._globalTimer and key then
		pcall(self._scheduler.cancel, self._globalTimer)
		self._globalTimer = nil
		self:startGlobalRefresh(key)
	end

	if self._friendsTimer then
		pcall(self._scheduler.cancel, self._friendsTimer)
		self._friendsTimer = nil

		local keys = {}
		for key2 in self._currentFriendsLeaderboardViewersById do
			table.insert(keys, key2)
		end
		table.clear(self._currentFriendsLeaderboardViewersById)

		for _, key2 in keys do
			self:startFriendsRefresh(key2)
		end
	end
end

function PlatformLeaderboardCache:cleanupForUserId(p: number)
	self:stopGlobalRefresh(p)
	self:stopFriendsRefresh(p)
end

function PlatformLeaderboardCache:teardown()
	if self._globalTimer then
		pcall(self._scheduler.cancel, self._globalTimer)
	end
	self._globalTimer = nil
	self._globalData = nil
	table.clear(self._globalEntriesByUserId)
	table.clear(self._currentlyActiveGlobalLeaderboardViewersByUserId)
	if self._friendsTimer then
		pcall(self._scheduler.cancel, self._friendsTimer)
	end
	self._friendsTimer = nil
	table.clear(self._currentFriendsLeaderboardViewersById)
	table.clear(self._friendsData)
	table.clear(self._userScoreEntries)
end

function PlatformLeaderboardCache:destroy()
	self:teardown()
end

return PlatformLeaderboardCache