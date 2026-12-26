local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local dependencies = require(FriendsLanding.dependencies)

local Roact = dependencies.Roact

return function(p, items)
	local element = p
	for _, item in items do
		element = Roact.createElement(item[1], item[2], { element })
	end

	return element
end