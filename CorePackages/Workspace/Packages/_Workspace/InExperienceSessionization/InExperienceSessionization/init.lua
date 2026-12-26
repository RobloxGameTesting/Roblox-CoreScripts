local parent = script.Parent
local SessionServiceWrapper = require(parent.SessionizationUtil).SessionServiceWrapper

local SessionType = require(script.SessionType)
local ExperienceMenuSessionManager = require(script.ExperienceMenuSessionManager)
local experienceMenuSessionManager = ExperienceMenuSessionManager.new(SessionServiceWrapper)

return {
	["jest.config"] = script["jest.config"],
	SessionType = SessionType,
	ExperienceMenuSessionManagerInstance = experienceMenuSessionManager,
}