local ContactImporter = script:FindFirstAncestor("ContactImporter")
local parent = ContactImporter.Parent
local getPlatformTarget = require(parent.Analytics).getPlatformTarget

return function(object)
	return function(_, p: string, p2: string, p3)
		object:setRBXEventStream(getPlatformTarget(), p, p2, p3)
	end
end