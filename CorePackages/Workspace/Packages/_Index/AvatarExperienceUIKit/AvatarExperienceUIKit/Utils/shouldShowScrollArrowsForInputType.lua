local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent
local Responsive = require(parent.Responsive)

local function shouldShowScrollArrowsForInputType(input: string): boolean
	return input ~= Responsive.Input.Touch
end

return shouldShowScrollArrowsForInputType