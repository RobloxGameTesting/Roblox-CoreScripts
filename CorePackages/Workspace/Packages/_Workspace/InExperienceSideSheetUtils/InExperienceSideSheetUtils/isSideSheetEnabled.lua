local InExperienceSideSheetUtils = script:FindFirstAncestor("InExperienceSideSheetUtils")
local parent = InExperienceSideSheetUtils.Parent

local isPioneerLaunch = require(parent.PioneerUtils).isPioneerLaunch

local defineFastFlag = game:DefineFastFlag("EnableSideSheet10", false)

return defineFastFlag or isPioneerLaunch()