local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local Cryo = require(parent.Cryo)
local InlineLayout = require(parent.InlineLayout)
local InlineRichText = require(parent.InlineRichText)

local TextElement = InlineLayout.Components.InlineLayoutElements.TextElement
local LinkElement = InlineLayout.Components.InlineLayoutElements.LinkElement

local v = { name = "u", attributes = {} }

local function createLegalLinkRenderer(callback)
	return function(p, p2)
		local href = p.attributes.href or ""
		local result = p2.processChildren(p, p2)
		local mapped = Cryo.List.map(result, function(p, layoutOrder)
			return TextElement.new({
				LayoutOrder = layoutOrder,
				EngineTags = Cryo.List.join({ v }, p.engineTags),
				Text = p.text,
				fontStyle = p2.styles.fontStyle,
				textStyle = p2.styles.textStyle,
			})
		end)

		if #mapped == 0 then
			return {}
		end

		return {
			LinkElement.new(mapped, {
				onActivated = function()
					callback(href)
				end,
			}),
		}
	end
end

return createLegalLinkRenderer