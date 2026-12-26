local BuyRobuxRouting = script:FindFirstAncestor("BuyRobuxRouting")
local parent = BuyRobuxRouting.Parent
local JestConfigs = require(parent.Dev.JestConfigs)

return {
	displayName = "BuyRobuxRouting",
	setupFilesAfterEnv = { JestConfigs.setupFiles.LogHandler },
}