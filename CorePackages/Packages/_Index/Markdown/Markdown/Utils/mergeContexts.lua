local Markdown = script:FindFirstAncestor("Markdown")
local parent = Markdown.Parent

local Dash = require(parent.Dash)
local Types = require(Markdown.Types)

local function mergeContexts(a, b)
	return Dash.joinDeep(a, b)
end
return mergeContexts