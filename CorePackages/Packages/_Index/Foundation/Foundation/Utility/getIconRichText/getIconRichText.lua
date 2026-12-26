local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local BuilderIcons = require(parent.BuilderIcons)
local Font = BuilderIcons.Font
local IconVariant = BuilderIcons.IconVariant

local function getIconRichText(p: string, p2): string
	local entry = Font[p2 or IconVariant.Regular]

	return `<font family="{entry.Family}" weight="{entry.Weight.Value}">{p}</font>`
end

return getIconRichText