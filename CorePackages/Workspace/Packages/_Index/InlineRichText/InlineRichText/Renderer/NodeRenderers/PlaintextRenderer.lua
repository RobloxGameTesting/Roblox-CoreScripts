local InlineRichText = script:FindFirstAncestor("InlineRichText")

local Types = require(InlineRichText.Types)

local function PlaintextRenderer(p, _)
	return {
		{
			text = p.text,
			engineTags = {},
		},
	}
end

return PlaintextRenderer