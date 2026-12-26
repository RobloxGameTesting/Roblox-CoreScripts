local Foundation = script:FindFirstAncestor("Foundation")
local Types = require(Foundation.Components.Types)

local function getGridSizeTag(value): string
	if typeof(value) == "number" then
		return `col-{value}`
	end
	local texts = {}

	for k, value2 in value do
		if typeof(value2) == "number" then
			table.insert(texts, `{k}-col-{value2}`)
		end
	end
	return table.concat(texts, " ")
end

return getGridSizeTag