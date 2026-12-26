local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local HttpRbxApiService = game:GetService("HttpRbxApiService")
local IXPService = game:GetService("IXPService")
local Players = game:GetService("Players")
local RobloxReplicatedStorage = game:GetService("RobloxReplicatedStorage")

local timeout = game:DefineFastInt("PlatformLeaderboardPushWaitTimeoutSeconds", 30)
local defineFastFlag = game:DefineFastFlag("PlatformLeaderboardsExposure2Enabled_V2", false)

local defineFastString = game:DefineFastString(
	"PlatformLeaderboardsExposure2Layer",
	"Social.PlatformLeaderboardsExposure2"
)

local defineFastFlag2 = game:DefineFastFlag("PlatformLeaderboardLocalizedUnitEnabled", false)

local defineFastFlag3 = game:DefineFastFlag("PlatformLeaderboardBadgeMetadataEnabled", false)

local defineFastFlag4 = game:DefineFastFlag("PlatformLeaderboardsIXPNoLeaderboardsShown_V3", false)

local parent = script.Parent
local parent2 = parent.Parent
local Signals = require(parent2.Signals)
local Url = require(parent2.CoreScriptsCommon).Url

local CoreScriptsRoactCommon = require(parent2.CoreScriptsRoactCommon)
local createSignalMap = CoreScriptsRoactCommon.Utilities.createSignalMap

local function getPlayerPermissionsModule() -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		local robloxGui = CoreGui:WaitForChild("RobloxGui")
		return require(robloxGui.Modules.PlayerPermissionsModule)
	end)
	return if success then result else nil
end

local function resolveIsLocalPlayerCreator() -- 1 equivalent call inferred from this helper
	local localPlayer = Players.LocalPlayer
	if not localPlayer then
		return false
	end
	local playerPermissionsModule = getPlayerPermissionsModule() -- inferred equivalent call
	if not playerPermissionsModule then
		return false
	end
	local success, result = pcall(function()
		return playerPermissionsModule.CanPlayerManagePlaceAsync(localPlayer)
	end)
	return success and result == true
end

local PlatformLeaderboardClientStore = {}
PlatformLeaderboardClientStore.__index = PlatformLeaderboardClientStore

function PlatformLeaderboardClientStore.new()
	local signal, setHasActiveLeaderboard = Signals.createSignal(false)
	local signal2, setGlobalLastRefreshedAt = Signals.createSignal(nil)
	local signal3, setFriendsLastRefreshedAt = Signals.createSignal(nil)
	local signal4, setUserScore = Signals.createSignal(nil)
	local signal5, setUserRank = Signals.createSignal(nil)
	local signal6, setUnit = Signals.createSignal(nil)
	local signal7, setUserFriendRank = Signals.createSignal(nil)
	local signal8, setUserFriendScore = Signals.createSignal(nil)
	local signal9, setUserIsVerified
	local signal10, setUserHasRobloxSubscription
	if defineFastFlag3 then
		signal9, setUserIsVerified = Signals.createSignal(nil)
		signal10, setUserHasRobloxSubscription = Signals.createSignal(nil)
	end

	local self = setmetatable({
		getHasActiveLeaderboard = signal,
		globalEntries = createSignalMap(),
		friendsEntries = createSignalMap(),
		getGlobalLastRefreshedAt = signal2,
		getFriendsLastRefreshedAt = signal3,
		getUserScore = signal4,
		getUserRank = signal5,
		getUnit = signal6,
		getUserFriendRank = signal7,
		getUserFriendScore = signal8,
		getUserIsVerified = signal9,
		getUserHasRobloxSubscription = signal10,
		_setHasActiveLeaderboard = setHasActiveLeaderboard,
		_setGlobalLastRefreshedAt = setGlobalLastRefreshedAt,
		_setFriendsLastRefreshedAt = setFriendsLastRefreshedAt,
		_setUserScore = setUserScore,
		_setUserRank = setUserRank,
		_setUnit = setUnit,
		_setUserFriendRank = setUserFriendRank,
		_setUserFriendScore = setUserFriendScore,
		_setUserIsVerified = setUserIsVerified,
		_setUserHasRobloxSubscription = setUserHasRobloxSubscription,
		_globalEntrySetters = {},
		_friendsEntrySetters = {},
		_conn = nil,
	}, PlatformLeaderboardClientStore)

	task.spawn(function()
		local platformLeaderboardPush = RobloxReplicatedStorage:WaitForChild(
			"PlatformLeaderboardPush",
			timeout
		)
		if not platformLeaderboardPush then
			return
		end
		self._conn = platformLeaderboardPush.OnClientEvent:Connect(function(object)
			self:_handleEvent(object)
		end)
	end)

	return self
end

function PlatformLeaderboardClientStore:_updateEntries(entries, entrySetters, entries2)
	local userIdSet = {}

	for _, entry in ipairs(entries2) do
		local userId = entry.userId
		userIdSet[userId] = true

		local entrySetter = entrySetters[userId]
		if entrySetter then
			entrySetter.setScore(entry.score)
			entrySetter.setRank(entry.rank)
			local data = entries.getData(userId, false)
			if
				data
				and (
					data.displayName ~= entry.displayName
					or defineFastFlag3
						and (
							data.isVerified ~= entry.isVerified
							or data.hasRobloxSubscription ~= entry.hasRobloxSubscription
						)
				)
			then
				entries.setData(
					userId,
					{
						getScore = data.getScore,
						getRank = data.getRank,
						displayName = entry.displayName,
						isVerified = if defineFastFlag3 then entry.isVerified else nil,
						hasRobloxSubscription = if defineFastFlag3 then entry.hasRobloxSubscription else nil,
					},
					false
				)
			end
		else
			local signal, setScore = Signals.createSignal(entry.score)
			local signal2, setRank = Signals.createSignal(entry.rank)

			entrySetters[userId] = {
				setScore = setScore,
				setRank = setRank,
			}

			entries.setData(
				userId,
				{
					getScore = signal,
					getRank = signal2,
					displayName = entry.displayName,
					isVerified = if defineFastFlag3 then entry.isVerified else nil,
					hasRobloxSubscription = if defineFastFlag3 then entry.hasRobloxSubscription else nil,
				},
				false
			)
		end
	end

	local allData = entries.getAllData(false)
	for k, _ in pairs(allData) do
		if not userIdSet[k] then
			entries.removeData(k, false)
			entrySetters[k] = nil
		end
	end
end

function PlatformLeaderboardClientStore:_handleEvent(object)
	if defineFastFlag and object.config ~= nil then
		IXPService:LogFlagLinkedUserLayerExposure(defineFastString)
	end
	if defineFastFlag4 and not resolveIsLocalPlayerCreator() then -- inferred equivalent call
		return
	end

	if object.type == "CONFIG_UPDATE" then
		self._setHasActiveLeaderboard(object.config ~= nil)
		self._setUnit(if object.config then object.config.unit else nil)
		if defineFastFlag2 and object.config then
			self:_fetchLocalizedUnit()
		end
	elseif object.type == "GLOBAL_LEADERBOARD_DATA" then
		if object.data then
			self:_updateEntries(self.globalEntries, self._globalEntrySetters, object.data.entries)
			self._setGlobalLastRefreshedAt(object.data.lastRefreshedAt)
		end
	elseif object.type == "FRIENDS_LEADERBOARD_DATA" then
		if object.data then
			self:_updateEntries(self.friendsEntries, self._friendsEntrySetters, object.data.entries)
			self._setFriendsLastRefreshedAt(object.data.lastRefreshedAt)
			if defineFastFlag2 then
				self:_updateUserFriendRankAndScore(object.data.entries)
			end
		end
	elseif object.type == "USER_SCORE" then
		if object.entry then
			self._setUserScore(object.entry.score)
			self._setUserRank(object.entry.rank)
			if defineFastFlag3 then
				self._setUserIsVerified(object.entry.isVerified)
				self._setUserHasRobloxSubscription(object.entry.hasRobloxSubscription)
			end
		else
			self._setUserScore(nil)
			self._setUserRank(nil)
			if defineFastFlag3 then
				self._setUserIsVerified(nil)
				self._setUserHasRobloxSubscription(nil)
			end
		end
	end
end

function PlatformLeaderboardClientStore:_updateUserFriendRankAndScore(entries)
	local localPlayer = Players.LocalPlayer
	if not localPlayer then
		return
	end
	local userId = localPlayer.UserId
	for _, entry in ipairs(entries) do
		if entry.userId == userId then
			self._setUserFriendRank(entry.rank)
			self._setUserFriendScore(entry.score)
			return
		end
	end
	self._setUserFriendRank(nil)
	self._setUserFriendScore(nil)
end

function PlatformLeaderboardClientStore:_fetchLocalizedUnit()
	task.spawn(function()
		local gameId = game.GameId
		local text = `{Url.APIS_URL}platform-leaderboards-api/v1/universes/{gameId}/leaderboard/localized`

		local success, result = pcall(function()
			return HttpRbxApiService:GetAsyncFullUrl(text)
		end)
		if not success then
			warn("[PlatformLeaderboard] Failed to fetch localized unit:", tostring(result))
			return
		end

		local success2, result2 = pcall(function()
			return HttpService:JSONDecode(result)
		end)
		if not success2 or typeof(result2) ~= "table" then
			warn("[PlatformLeaderboard] Failed to decode localized unit response")
			return
		end

		local localizedUnit = result2.localizedUnit
		if typeof(localizedUnit) == "string" then
			self._setUnit(localizedUnit)
		end
	end)
end

function PlatformLeaderboardClientStore:fireTabOpened(tabType: string)
	local platformLeaderboardTabOpened = RobloxReplicatedStorage:FindFirstChild("PlatformLeaderboardTabOpened")
	if platformLeaderboardTabOpened then
		platformLeaderboardTabOpened:FireServer({ tabType = tabType })
	end
end

function PlatformLeaderboardClientStore:fireTabClosed(tabType: string)
	local platformLeaderboardTabClosed = RobloxReplicatedStorage:FindFirstChild("PlatformLeaderboardTabClosed")
	if platformLeaderboardTabClosed then
		platformLeaderboardTabClosed:FireServer({ tabType = tabType })
	end
end

function PlatformLeaderboardClientStore:destroy()
	if self._conn then
		self._conn:Disconnect()
		self._conn = nil
	end
end

return PlatformLeaderboardClientStore