local parent = script:FindFirstAncestor("Moments").Parent
local MomentsTypes = require(parent.MomentsTypes)

local function getSeededCommentCount(p)
	if p == nil then
		return nil
	end
	return p.count
end

return getSeededCommentCount