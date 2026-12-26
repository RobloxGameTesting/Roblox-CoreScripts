local SocialUpsell = script:FindFirstAncestor("SocialUpsell")
local parent = SocialUpsell.Parent

local Cryo = require(parent.Cryo)

local v = {}

return function(p, p2)
	return Cryo.Dictionary.join(p or v, {
		isInExperience = if p2 then p2.isInExperience else false,
	})
end