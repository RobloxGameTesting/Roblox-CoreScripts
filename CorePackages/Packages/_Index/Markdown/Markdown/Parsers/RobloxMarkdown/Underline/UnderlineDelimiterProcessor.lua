local Markdown = script:FindFirstAncestor("Markdown")
local parent = Markdown.Parent
local CommonMark = require(parent.CommonMark)
local Underline = require(script.Parent.Underline)

local UnderlineDelimiterProcessor = {}

function UnderlineDelimiterProcessor.new()
	return CommonMark.Parser.Delimiter.EmphasisLikeDelimiterProcessor.new(95, {
		minLength = 2,
		createStrongEmphasis = Underline,
	})
end

return UnderlineDelimiterProcessor