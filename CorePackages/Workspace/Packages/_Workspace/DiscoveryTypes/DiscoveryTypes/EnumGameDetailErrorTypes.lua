local parent = script.Parent.Parent
local FFlagLuaAppInExperienceDetailsPrompt = require(parent.SharedFlags).FFlagLuaAppInExperienceDetailsPrompt

return {
	ExperienceUnavailable = "ExperienceUnavailable",
	NetworkError = FFlagLuaAppInExperienceDetailsPrompt and "NetworkError" or nil,
}