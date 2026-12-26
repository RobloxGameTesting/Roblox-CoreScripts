local SocialLibraries = script:FindFirstAncestor("SocialLibraries")
local dependencies = require(SocialLibraries.dependencies)
local Roact = dependencies.Roact

local function new(blockLayout, list)
	list = list or {}

	local children = { blockLayout = blockLayout }

	for layoutOrder, item in ipairs(list) do
		local size = item.size
		local element = item.element

		children[layoutOrder .. "-block"] = Roact.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = size,
			LayoutOrder = layoutOrder,
		}, { child = element })
	end

	return children
end

return new