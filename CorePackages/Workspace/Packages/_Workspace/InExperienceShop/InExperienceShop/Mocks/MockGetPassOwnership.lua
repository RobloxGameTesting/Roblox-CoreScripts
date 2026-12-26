local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local Promise = require(parent.Promise)

local function getPassOwnership(_, _: number)
	return Promise.resolve(false)
end

return { getPassOwnership = getPassOwnership }