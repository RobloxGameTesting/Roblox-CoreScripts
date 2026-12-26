local BuyRobuxInExperience = script:FindFirstAncestor("BuyRobuxInExperience")
local parent = BuyRobuxInExperience.Parent
local JestConfigs = require(parent.Dev.JestConfigs)

return {
	displayName = "BuyRobuxInExperience",
	setupFilesAfterEnv = { JestConfigs.setupFiles.LogHandler },
}