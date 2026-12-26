local SocialLibraries = script:FindFirstAncestor("SocialLibraries")
local dependencies = require(SocialLibraries.dependencies)
local Roact = dependencies.Roact

local new = require(script.Parent.new)

local function vertical(p)
	local element = Roact.createElement("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder })
	return new(element, p)
end

return vertical