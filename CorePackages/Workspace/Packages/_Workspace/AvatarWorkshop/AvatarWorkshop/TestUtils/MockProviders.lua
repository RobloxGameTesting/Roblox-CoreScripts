local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)

local ContextProviders = require(AvatarWorkshop.Internal.ContextProviders)

local function MockProviders(props)
	return React.createElement(
		ContextProviders,
		{ theme = "Dark" },
		props.children
	)
end

return MockProviders