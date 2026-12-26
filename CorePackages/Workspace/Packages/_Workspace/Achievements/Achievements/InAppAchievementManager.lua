local Achievements = script:FindFirstAncestor("Achievements")
local AvatarEditorService = game:GetService("AvatarEditorService")

local parent = Achievements.Parent
local Signal = require(parent.Signal)
local Signals = require(parent.Signals)
local Achievement = require(Achievements.Achievement.Achievement)
local Logger = require(Achievements.Logger)
local LoginStatus = require(parent.RobloxAppEnums).LoginStatus
local HttpRequest = require(parent.HttpRequest)

local SharedFlags = require(parent.SharedFlags)
local FFlagUseSignalsForAuthenticationStatus = SharedFlags.FFlagUseSignalsForAuthenticationStatus

local getAuthenticationStatusStore = if FFlagUseSignalsForAuthenticationStatus
	then require(parent.AuthenticationStatus).GetAuthenticationStatusStore
	else nil

local GetXboxLoginConsecutiveDays = require(Achievements.Requests.GetXboxLoginConsecutiveDays)

local VoteCountRefresher = require(Achievements.AchievementDataRefresher.VoteCountRefresher)

local FFlagLuaAppDefaultHttpRetry = require(parent.SharedFlags).FFlagLuaAppDefaultHttpRetry

local FFlagGateLoginStreaksByAchievementAvailability = require(Achievements.Flags.FFlagGateLoginStreaksByAchievementAvailability)
local FFlagFixAvatarSaveAchievementListenerRace = require(Achievements.Flags.FFlagFixAvatarSaveAchievementListenerRace)

local achievementServiceIsAchievementAvailable = game:GetEngineFeature("AchievementServiceIsAchievementAvailable")
local config = HttpRequest.config({
	requestFunction = function(p, p2, p3)
		return HttpRequest.requestFunctions.HttpRbxApi(p, p2, p3)
	end,
	maxRetryCount =
		if FFlagLuaAppDefaultHttpRetry then game:DefineFastInt("InAppAchievementManagerHttpRetryCount", 4) else nil,
})

local PlatformCloudStorageService
pcall(function()
	PlatformCloudStorageService = game:GetService("PlatformCloudStorageService")
end)

local AchievementService

pcall(function()
	AchievementService = game:GetService("AchievementService")
end)

local InAppAchievementManager = ({})

function InAppAchievementManager:startUp()
	task.spawn(function()
		self:initAchievements()
	end)
end

function InAppAchievementManager:initAchievements()
	local readableSignal, v = Signal.createReadableSignal(0)
	local readableSignal2, callback = Signal.createReadableSignal(0)
	local readableSignal3, callback2 = Signal.createReadableSignal(false)

	VoteCountRefresher:init(v, self.store, self.requestImpl, self.platformCloudStorageService)

	self.achievementPollster = Achievement.newWithRefresher(
		Achievement.NAMES.ACHIEVEMENT_POLLSTER,
		readableSignal,
		VoteCountRefresher,
		self.achievementService
	)

	self.achievement3DayRoll = Achievement.new(
		Achievement.NAMES.ACHIEVEMENT_3_DAY_ROLL,
		readableSignal2,
		self.achievementService
	)

	self.achievement10DayRoll = Achievement.new(
		Achievement.NAMES.ACHIEVEMENT_10_DAY_ROLL,
		readableSignal2,
		self.achievementService
	)

	self.achievement20DayRoll = Achievement.new(
		Achievement.NAMES.ACHIEVEMENT_20_DAY_ROLL,
		readableSignal2,
		self.achievementService
	)

	self.achievementOneNameManyFaces = Achievement.new(
		Achievement.NAMES.ACHIEVEMENT_ONE_NAME_MANY_FACES,
		readableSignal3,
		self.achievementService
	)

	self:setupAchievements(callback, callback2)
end

function InAppAchievementManager:hasPendingLoginStreakAchievement(): boolean
	for _, v in {
		self.achievement3DayRoll,
		self.achievement10DayRoll,
		self.achievement20DayRoll,
	} do
		if v.hasAchieved == false and self.achievementService:IsAchievementAvailable(v.achievementName) then
			return true
		end
	end
	return false
end

function InAppAchievementManager:setupAchievements(callback, callback2)
	local v
	if FFlagGateLoginStreaksByAchievementAvailability and achievementServiceIsAchievementAvailable then
		v = self:hasPendingLoginStreakAchievement()
	else
		v = self.achievement3DayRoll.hasAchieved == false
			or self.achievement10DayRoll.hasAchieved == false
			or self.achievement20DayRoll.hasAchieved == false
	end

	if v then
		GetXboxLoginConsecutiveDays(self.requestImpl):andThen(function(p)
			if p.responseBody == nil then
				Logger:warning("Response body is empty.")
				return
			end

			local count = p.responseBody.count
			if count == nil then
				Logger:warning("Day count is missing.")
				return
			end

			callback(count)
		end):catch(function(err)
			Logger:warning(err)
		end)
	end

	if FFlagFixAvatarSaveAchievementListenerRace and self.saveAvatarCompletedConnection then
		self.saveAvatarCompletedConnection:Disconnect()
		self.saveAvatarCompletedConnection = nil
	end

	if self.achievementOneNameManyFaces.hasAchieved == false then
		if FFlagFixAvatarSaveAchievementListenerRace then
			local promptSaveAvatarCompletedConnection
			promptSaveAvatarCompletedConnection = self.avatarEditorService.PromptSaveAvatarCompleted:Connect(
				function(avatarPromptResult)
					if
						avatarPromptResult == Enum.AvatarPromptResult.Success
						and promptSaveAvatarCompletedConnection.Connected
					then
						promptSaveAvatarCompletedConnection:Disconnect()
						if self.saveAvatarCompletedConnection == promptSaveAvatarCompletedConnection then
							self.saveAvatarCompletedConnection = nil
						end
						callback2(true)
					end
				end
			)
			self.saveAvatarCompletedConnection = promptSaveAvatarCompletedConnection
			return
		end
		self.saveAvatarCompletedConnection = self.avatarEditorService.PromptSaveAvatarCompleted:Connect(
			function(avatarPromptResult)
				if avatarPromptResult == Enum.AvatarPromptResult.Success then
					callback2(true)
					self.saveAvatarCompletedConnection:Disconnect()
					self.saveAvatarCompletedConnection = nil
				end
			end
		)
	end
end

function InAppAchievementManager:shutDown()
	self.achievementPollster = nil
	self.achievement3DayRoll = nil
	self.achievement10DayRoll = nil
	self.achievement20DayRoll = nil
	VoteCountRefresher:stop()

	if self.saveAvatarCompletedConnection and self.saveAvatarCompletedConnection.Connected then
		self.saveAvatarCompletedConnection:Disconnect()
		self.saveAvatarCompletedConnection = nil
	end
end

function InAppAchievementManager.new(
	store,
	requestImpl,
	avatarEditorService,
	platformCloudStorageService,
	achievementService
)
	local self = setmetatable({
		store = store,
		requestImpl = requestImpl or config,
		avatarEditorService = avatarEditorService or AvatarEditorService,
		platformCloudStorageService = platformCloudStorageService or PlatformCloudStorageService,
		achievementService = achievementService or AchievementService,
	}, { __index = InAppAchievementManager })

	if FFlagUseSignalsForAuthenticationStatus then
		self._authStatusInitialized = false
		self._lastAuthStatus = nil
		self._disposeAuthStatus = Signals.createEffect(function(p)
			local status = getAuthenticationStatusStore(false).getStatus(p)
			if not self._authStatusInitialized then
				self._authStatusInitialized = true
				self._lastAuthStatus = status
				return
			end
			if status ~= self._lastAuthStatus then
				self._lastAuthStatus = status
				if status == LoginStatus.LOGGED_IN then
					self:startUp()
				elseif status == LoginStatus.LOGGED_OUT then
					self:shutDown()
				end
			end
		end)
	else
		store.changed:connect(function(a, b)
			local v
			if a.AuthenticationStatus then
				v = a.AuthenticationStatus.status
			else
				v = LoginStatus.UNKNOWN
			end

			local v2
			if b.AuthenticationStatus then
				v2 = b.AuthenticationStatus.status
			else
				v2 = LoginStatus.UNKNOWN
			end
			if v ~= v2 then
				if v == LoginStatus.LOGGED_IN then
					self:startUp()
				elseif v == LoginStatus.LOGGED_OUT then
					self:shutDown()
				end
			end
		end)
	end

	return self
end

return InAppAchievementManager