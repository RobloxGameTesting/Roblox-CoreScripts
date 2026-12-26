local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)

local function useViewCompatibilityDetails()
	return React.useCallback(function() end, {})
end

return useViewCompatibilityDetails