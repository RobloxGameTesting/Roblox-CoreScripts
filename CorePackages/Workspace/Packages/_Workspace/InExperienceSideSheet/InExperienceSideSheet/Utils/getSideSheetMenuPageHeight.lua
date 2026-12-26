local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")

local Constants = require(InExperienceSideSheet.Common.Constants)

return function(a: number, b: number)
	return a - Constants.MenuScreenMargin * 2 - b
end