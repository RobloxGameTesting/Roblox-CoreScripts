local InlineRichText = script:FindFirstAncestor("InlineRichText")
local parent = InlineRichText.Parent
local Foundation = require(parent.Foundation)
local result = require(InlineRichText.Logger):new(script.Name)

local isBuilderIcon = Foundation.Utility.isBuilderIcon

local IconElement = require(InlineRichText.Renderer.InlineElements.IconElement)

local Types = require(InlineRichText.Types)

local function IconRenderer(p, p2)
	local name = p.attributes.name
	if not name then
		result:warning("IconRenderer: No name provided for icon")
		return {}
	end
	if not isBuilderIcon(name) then
		result:warning(
			`IconRenderer: Icon {name} is not a builder icon. You must provide a Foundation builder icon name.`
		)
		return {}
	end

	return {
		IconElement.new({
			name = name,
			size = tonumber(p.attributes.size) or p2.styles.fontStyle.FontSize or 18,
		}),
	}
end

return IconRenderer