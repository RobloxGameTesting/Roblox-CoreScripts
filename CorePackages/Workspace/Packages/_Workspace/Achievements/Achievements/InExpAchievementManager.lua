local Achievements = script:FindFirstAncestor("Achievements")
local parent = Achievements.Parent
local Signal = require(parent.Signal)
local Achievement = require(Achievements.Achievement.Achievement)
local Logger = require(Achievements.Logger)
local HttpRequest = require(parent.HttpRequest)
local GetUserRecentExperiences = require(Achievements.Requests.GetUserRecentExperiences)
local Dash = require(parent.Dash)

local TimeRefresher = require(Achievements.AchievementDataRefresher.TimeRefresher)
local FriendCountRefresher = require(Achievements.AchievementDataRefresher.FriendCountRefresher)
local FFlagLuaAppDefaultHttpRetry = require(parent.SharedFlags).FFlagLuaAppDefaultHttpRetry

local FFlagInExpAchievementsIsolateStartUpErrors = require(Achievements.Flags.FFlagInExpAchievementsIsolateStartUpErrors)

local config = HttpRequest.config({
	requestFunction = function(p, p2, p3)
		return HttpRequest.requestFunctions.HttpRbxApi(p, p2, p3)
	end,
	maxRetryCount =
		if FFlagLuaAppDefaultHttpRetry then game:DefineFastInt("InExpAchievementManagerHttpRetryCount", 4) else nil,
})

local PlatformFriendsService
pcall(function()
	PlatformFriendsService = game:GetService("PlatformFriendsService")
end)

local PlatformCloudStorageService
pcall(function()
	PlatformCloudStorageService = game:GetService("PlatformCloudStorageService")
end)

local AchievementService
pcall(function()
	AchievementService = game:GetService("AchievementService")
end)

local Players = game:GetService("Players")

local PlatformService

pcall(function()
	PlatformService = game:GetService("PlatformService")
end)

local InExpAchievementManager = ({})

function InExpAchievementManager:startUp()
	local readableSignal, v = Signal.createReadableSignal(0)
	local readableSignal2, callback = Signal.createReadableSignal(0)

	local readableSignal3, callback2 = Signal.createReadableSignal(0)

	local readableSignal4, v2 = Signal.createReadableSignal(0)

	TimeRefresher:init(v, 3600)
	FriendCountRefresher:init(v2, self.playersService)

	self.achievementMarathon = Achievement.newWithRefresher(
		Achievement.NAMES.ACHIEVEMENT_MARATHON,
		readableSignal,
		TimeRefresher,
		self.achievementService
	)
	self.achievementFoursCompany = Achievement.newWithRefresher(
		Achievement.NAMES.ACHIEVEMENT_FOURS_COMPANY,
		readableSignal4,
		FriendCountRefresher,
		self.achievementService
	)
	self.achievementScout = Achievement.new(
		Achievement.NAMES.ACHIEVEMENT_SCOUT,
		readableSignal2,
		self.achievementService
	)
	self.achievementExplorer = Achievement.new(
		Achievement.NAMES.ACHIEVEMENT_EXPLORER,
		readableSignal2,
		self.achievementService
	)
	self.achievementTrailblazer = Achievement.new(
		Achievement.NAMES.ACHIEVEMENT_TRAILBLAZER,
		readableSignal2,
		self.achievementService
	)

	self.achievementStrengthInNumbers = Achievement.new(
		Achievement.NAMES.ACHIEVEMENT_STRENGTH_IN_NUMBERS,
		readableSignal3,
		self.achievementService
	)
	if FFlagInExpAchievementsIsolateStartUpErrors then
		local success, result = pcall(self._checkStrengthInNumbers, self, callback2)
		if not success then
			Logger:warning("Failed to check Strength In Numbers achievement: " .. tostring(result))
		end

		local success2, result2 = pcall(self._checkJoinExperienceAchievements, self, callback)
		if not success2 then
			Logger:warning("Failed to check join experience achievements: " .. tostring(result2))
		end
	else
		self:_checkStrengthInNumbers(callback2)

		self:_checkJoinExperienceAchievements(callback)
	end
end

function InExpAchievementManager:_checkJoinExperienceAchievements(callback)
	if
		self.achievementScout.hasAchieved == false
		or self.achievementExplorer.hasAchieved == false
		or self.achievementTrailblazer.hasAchieved == false
	then
		if self.platformCloudStorageService and self.platformCloudStorageService:IsUserDataAvailable() then
			local data = self.platformCloudStorageService:GetUserDataAsync("ExperiencesPlayed").data or {}

			if #data < 15 and not Dash.includes(data, game.GameId) then
				table.insert(data, game.GameId)
				self.platformCloudStorageService:SetUserDataAsync("ExperiencesPlayed", { data = data })
			end
			callback(#data)
		else
			GetUserRecentExperiences(self.requestImpl):andThen(function(p)
				callback(p)
			end):catch(function(err)
				Logger:warning(err)
			end)
		end
	end
end

function InExpAchievementManager:_checkStrengthInNumbers(callback)
	if self.achievementStrengthInNumbers.hasAchieved == false then
		local localPlayer = self.playersService.LocalPlayer

		if
			localPlayer
			and localPlayer.FollowUserId ~= 0
			and localPlayer:IsFriendsWithAsync(localPlayer.FollowUserId)
			and self.playersService:GetPlayerByUserId(localPlayer.FollowUserId)
		then
			callback(0)
		end
	end
end

function InExpAchievementManager.new(
	requestImpl,
	platformFriendsService,
	platformCloudStorageService,
	achievementService,
	playersService,
	platformService
)
	return setmetatable({
		requestImpl = requestImpl or config,
		platformFriendsService = platformFriendsService or PlatformFriendsService,
		platformCloudStorageService = platformCloudStorageService or PlatformCloudStorageService,
		achievementService = achievementService or AchievementService,
		playersService = playersService or Players,
		platformService = platformService or PlatformService,
	}, { __index = InExpAchievementManager })
end

return InExpAchievementManager