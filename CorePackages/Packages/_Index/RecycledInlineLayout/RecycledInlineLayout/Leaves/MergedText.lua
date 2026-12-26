local RecycledInlineLayout = script:FindFirstAncestor("RecycledInlineLayout")

local TextBase = require(RecycledInlineLayout.Leaves.TextBase)
local TextView = require(RecycledInlineLayout.Leaves.TextView)
local Types = require(RecycledInlineLayout.Types)
local defineLeaf = require(RecycledInlineLayout.Definitions.defineLeaf)
local getFontFace = require(RecycledInlineLayout.Utils.getFontFace)

local _, definition = defineLeaf({
	name = "MergedText",

	view = TextView,
	pool = TextView,
	props = {
		Markup = { layout = "none", delivery = "binding" },
		fontStyle = { layout = "none", delivery = "binding" },
		textStyle = { layout = "none", delivery = "binding" },

		strokeStyle = { layout = "none", delivery = "binding" },
		strokeThickness = { layout = "none", delivery = "binding" },
	},
	measure = function(p, p2)
		local fontSize = if p.fontStyle and p.fontStyle.FontSize then p.fontStyle.FontSize else 16
		return TextBase.withFoundationPadding(
			p2.measureText(p.Markup or "", getFontFace(p.fontStyle), fontSize, true),
			p.fontStyle,
			p2
		)
	end,
})

return { definition = definition }