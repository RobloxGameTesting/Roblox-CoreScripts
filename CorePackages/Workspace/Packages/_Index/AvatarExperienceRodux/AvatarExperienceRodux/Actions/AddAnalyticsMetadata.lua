local AvatarExperienceRodux = script:FindFirstAncestor("AvatarExperienceRodux")
local parent = AvatarExperienceRodux.Parent
local makeActionCreator = require(parent.Rodux).makeActionCreator
local AvatarExperienceModel = require(parent.AvatarExperienceModel)

return makeActionCreator(script.Name, function(metadata)
	return { metadata = metadata }
end)