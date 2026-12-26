local InExperienceContainer = script:FindFirstAncestor("InExperienceContainer")
local parent = InExperienceContainer.Parent

local makeActionCreator = require(parent.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(screenSize)
	return { screenSize = screenSize }
end)