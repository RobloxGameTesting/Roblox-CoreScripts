local Markdown = script:FindFirstAncestor("Markdown")
local parent = Markdown.Parent

local Types = require(Markdown.Types)

local flag = false

local function loadRecycledInlineLayout()
	local RecycledInlineLayout = require(parent.RecycledInlineLayout)
	if RecycledInlineLayout.isSupported then
		return RecycledInlineLayout
	end
	if not flag then
		flag = true
		warn("MarkdownViewer: RecycledInlineLayout needs FFlagViewRecyclerReact08; using the old InlineLayout.")
	end
	return nil
end

return loadRecycledInlineLayout