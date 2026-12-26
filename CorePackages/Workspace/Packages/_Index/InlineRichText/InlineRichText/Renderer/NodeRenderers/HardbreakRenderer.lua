local InlineRichText = script:FindFirstAncestor("InlineRichText")
local parent = InlineRichText.Parent
local InlineLayout = require(parent.InlineLayout)

local HardBreakElement = InlineLayout.Components.InlineLayoutElements.HardBreakElement

local Types = require(InlineRichText.Types)

local function HardbreakRenderer(_, _)
	return { HardBreakElement }
end

return HardbreakRenderer