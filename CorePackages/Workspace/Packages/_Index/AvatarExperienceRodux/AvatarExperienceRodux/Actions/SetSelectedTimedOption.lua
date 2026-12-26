local AvatarExperienceRodux = script:FindFirstAncestor("AvatarExperienceRodux")

local parent = AvatarExperienceRodux.Parent
local Rodux = require(parent.Rodux)
local AvatarExperienceModel = require(parent.AvatarExperienceModel)

return Rodux.makeActionCreator(script.Name, function(itemId: string, selectedTimedOptionIndex: number?, itemType)
	return {
		itemId = itemId,
		selectedTimedOptionIndex = selectedTimedOptionIndex,
		itemType = itemType,
	}
end)