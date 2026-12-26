local ProfileShareLinks = script:FindFirstAncestor("ProfileShareLinks")
local parent = ProfileShareLinks.Parent
local getPlatformTarget = require(parent.Analytics).getPlatformTarget

return function(object)
	return function(_, p: string, p2: string, p3)
		local v = if p3 then p3.context else p
		object:setRBXEventStream(getPlatformTarget(), v, p2, p3)
	end
end