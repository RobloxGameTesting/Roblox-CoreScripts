local Markdown = script:FindFirstAncestor("Markdown")
local Types = require(Markdown.Types)

local function assignIndex(node, index: number) -- 1 equivalent call inferred from this helper
	node.index = index
	if node.children then
		for k, child in node.children do
			assignIndex(child, k)
		end
	end
end

local function indexTree(node)
	assignIndex(node, 1) -- inferred equivalent call
	return node
end

return indexTree