local parent = script:FindFirstAncestor("Utils").Parent
local defaultTokenColors = require(script.defaultTokenColors)

local Types = require(parent.Types)

local Theme = {
	tokenColors = {},
	defaultColors = defaultTokenColors,
}

function Theme.setColors(defaultTokenColors)
	assert(type(defaultTokenColors) == "table", "Theme.updateColors expects a table")

	for k, defaultTokenColor in defaultTokenColors do
		Theme.tokenColors[k] = defaultTokenColor
	end
end

function Theme.getColoredRichText(color: Color3, p: string): string
	return '<font color="#' .. color:ToHex() .. '">' .. p .. "</font>"
end

function Theme.getColor(key)
	return Theme.tokenColors[key]
end

Theme.setColors(defaultTokenColors)

return Theme