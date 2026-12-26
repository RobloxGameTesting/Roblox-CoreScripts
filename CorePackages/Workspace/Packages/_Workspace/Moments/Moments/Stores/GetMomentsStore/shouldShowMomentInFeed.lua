local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsTypes = require(parent.MomentsTypes)

local MomentStatus = MomentsTypes.Enums.MomentStatus

local function shouldShowMomentInFeed(p): boolean
	if p.status == MomentStatus.Deleted then
		return false
	end

	if p.isModerated == true then
		return false
	end

	return true
end

return shouldShowMomentInFeed