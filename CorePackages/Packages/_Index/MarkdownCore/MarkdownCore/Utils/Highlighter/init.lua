local parent = script:FindFirstAncestor("Utils").Parent
local Types = require(parent.Types)
local Utility = require(script.Utility)
local Theme = require(script.Theme)
local defaultTokenColors = require(script.Theme.defaultTokenColors)

local Highlighter = { defaultLexer = require(script.Lexer) }

function Highlighter.highlight(p: string, colors)
	if colors then
		Theme.setColors(colors)
	else
		Theme.setColors(defaultTokenColors)
	end
	p = Utility.convertTabsToSpaces(Utility.removeControlChars(p))
	local defaultLexer = Highlighter.defaultLexer
	local color = Theme.getColor("iden")
	local text = ""
	for k, v in defaultLexer.scan(p) do
		local color2 = Theme.getColor(k) or color
		text ..= Theme.getColoredRichText(color2, Utility.sanitizeRichText(v))
	end
	return text
end

function Highlighter.getTokenColor(p)
	return Theme.getColor(p)
end

return Highlighter