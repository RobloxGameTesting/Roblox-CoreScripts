local InExperienceTopBar = script:FindFirstAncestor("InExperienceTopBar")

local FFlagTopBarSignalizeSetCores = require(InExperienceTopBar.Flags).FFlagTopBarSignalizeSetCores
return {
	GetTopBarStore = if FFlagTopBarSignalizeSetCores then require(script.GetTopBarStore) else nil,
}