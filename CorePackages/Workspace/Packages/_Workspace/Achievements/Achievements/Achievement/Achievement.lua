local Achievements = script:FindFirstAncestor("Achievements")
local parent = Achievements.Parent

local LoggingProtocol = require(parent.LoggingProtocol)
local Signal = require(parent.Signal)

local AchievementRules = require(script.Parent.AchievementRules)
local AchievementConstants = require(script.Parent.AchievementConstants)

local AchievementTelemetry = require(script.Parent.AchievementTelemetry)

local Achievement = { NAMES = AchievementConstants.ACHIEVEMENT_NAMES }

function Achievement:_init(achievementName, object, achievementService)
	self.achievementService = achievementService
	self.achievementName = achievementName
	self.achievementRule = AchievementRules[achievementName]
	self.achievementAwardedCallbacks = {}
	self.hasAchieved = nil
	assert(self.achievementRule, "Achievement rule not found for " .. tostring(achievementName))

	if self.achievementService:IsAvailable() then
		pcall(function()
			self.hasAchieved = self.achievementService:HasAchieved(achievementName)
		end)

		if self.hasAchieved == false then
			self.achievementDataSubscription = object:subscribe(function(p)
				if self.achievementRule(p) then
					self:grantAchievement(self.achievementName)
				end
			end)
		end
	end
end

function Achievement:grantAchievement(achievementName)
	if self.hasAchieved == false then
		local _, result = pcall(function()
			return self.achievementService:GrantAchievement(achievementName)
		end)

		local default = LoggingProtocol.default
		default:logRobloxTelemetryEvent(AchievementTelemetry, nil, {
			achievementName = achievementName,
			grantedState = tostring(result),
		})
		if result == true then
			self.hasAchieved = true
			self.achievementDataSubscription:unsubscribe()
			for _, achievementAwardedCallback in self.achievementAwardedCallbacks do
				achievementAwardedCallback(achievementName)
			end
		end
	end
end

function Achievement:registerOnAchievementAwardedListener(achievementAwardedCallback)
	self.achievementAwardedCallbacks[achievementAwardedCallback] = achievementAwardedCallback
	return {
		unsubscribe = function()
			self.achievementAwardedCallbacks[achievementAwardedCallback] = nil
		end,
	}
end

function Achievement.new(p, p2, p3)
	local self = {}
	setmetatable(self, { __index = Achievement })
	self:_init(p, p2, p3)
	return self
end

function Achievement.newWithRefresher(p, p2, object, p3)
	local achievement = Achievement.new(p, p2, p3)

	if achievement.hasAchieved == false then
		object:start()
		achievement:registerOnAchievementAwardedListener(function()
			object:stop()
		end)
	end

	return achievement
end

return Achievement