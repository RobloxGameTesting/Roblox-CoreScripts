local AvatarExperienceNavigation = script:FindFirstAncestor("AvatarExperienceNavigation")
local parent = AvatarExperienceNavigation.Parent

local logger = require(parent.AppDebug).LogTree.logger("ax.rn.overlay")

return function(p, flag: boolean?)
	logger:info("onOverlayClosed {}, captureFocus: {}", p, flag)
end