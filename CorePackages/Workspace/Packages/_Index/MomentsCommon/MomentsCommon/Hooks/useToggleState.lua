local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local ReactUtils = require(parent.ReactUtils)

return ReactUtils.useToggleState