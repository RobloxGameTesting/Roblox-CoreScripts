local BuildExperiencePlaytestLaunch = script:FindFirstAncestor("BuildExperiencePlaytestLaunch")
local parent = BuildExperiencePlaytestLaunch.Parent

local Signals = require(parent.Signals)
local createPlaytestLoadingStore = require(script.createPlaytestLoadingStore)

return Signals.createComputed(createPlaytestLoadingStore)