local SocialCommon = script:FindFirstAncestor("SocialCommon")
local parent = SocialCommon.Parent
local FormFactor = require(parent.FormFactor)
local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

return function()
	return useSelector(function(p)
		return p.FormFactor == FormFactor.Enums.FormFactor.WIDE
	end)
end