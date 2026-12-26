local AvatarExperienceRodux = script:FindFirstAncestor("AvatarExperienceRodux")
local parent = AvatarExperienceRodux.Parent
local ArgCheck = require(parent.ArgCheck)
local Rodux = require(parent.Rodux)

return Rodux.makeActionCreator(script.Name, function(errorOccurred)
	ArgCheck.isType(errorOccurred, "boolean", "Actions.SetCameraButton.errorOccurred")
	return { errorOccurred = errorOccurred }
end)