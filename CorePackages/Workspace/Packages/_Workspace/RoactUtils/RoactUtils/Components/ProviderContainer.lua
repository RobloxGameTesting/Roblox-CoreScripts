local RoactUtils = script:FindFirstAncestor("RoactUtils")
local parent = RoactUtils.Parent

local React = require(parent.React)

local function ProviderContainer(props)
	local providers = props.providers or {}
	local children = props.children

	local children2 = { PageWrapper = React.createElement("Folder", {}, children) }

	for i = #providers, 1, -1 do
		local provider = providers[i]
		children2 = {
			ProviderChildren = React.createElement(provider.class, provider.props, children2),
		}
	end

	return React.createElement("Folder", nil, children2)
end

return ProviderContainer