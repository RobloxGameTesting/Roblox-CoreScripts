local AmpUpsell = script:FindFirstAncestor("AmpUpsell")
local parent = AmpUpsell.Parent
local getPlatformTarget = require(parent.Analytics).getPlatformTarget

return function(object)
	return function(p: string, p2: string, p3)
		object:SendEventDeferred(getPlatformTarget(), p, p2, p3)
	end
end