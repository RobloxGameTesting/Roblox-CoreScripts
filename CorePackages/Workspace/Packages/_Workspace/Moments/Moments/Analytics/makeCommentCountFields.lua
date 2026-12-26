local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsTypes = require(parent.MomentsTypes)

local function makeCommentCountFields(p)
	if p == nil or p.count == nil then
		return {}
	end
	return { totalCommentCount = tostring(p.count) }
end

return makeCommentCountFields