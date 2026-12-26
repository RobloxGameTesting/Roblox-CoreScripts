local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local AvatarExperienceUIKit = require(parent.AvatarExperienceUIKit)

local function shouldRenderIndicatorStack(a, b): boolean
	return a ~= nil or b ~= nil
end

return shouldRenderIndicatorStack