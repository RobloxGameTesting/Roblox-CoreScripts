local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Badge = require(Foundation.Components.Badge)
local BadgeVariant = require(Foundation.Enums.BadgeVariant)
local PaneTypes = require(script.Parent.PaneTypes)
local Text = require(Foundation.Components.Text)
local View = require(Foundation.Components.View)
local usePaneItemVariants = require(script.Parent.usePaneItemVariants)
local useTokens = require(Foundation.Providers.Style.useTokens)

local function PaneItem(props)
	local tokens = useTokens()
	local paneItemVariants = usePaneItemVariants(tokens, props.depth, props.isActive)

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		onActivated = if props.onActivated ~= nil
			then function()
				if props.onActivated ~= nil then
					props.onActivated(props.item)
				end
			end
			else nil,

		padding = paneItemVariants.container.padding,
		tag = paneItemVariants.container.tag,
		testId = props.testId,
	}, {
		Text = React.createElement(Text, {
			LayoutOrder = 1,
			tag = paneItemVariants.text.tag,
			testId = `{props.testId}--text`,
			Text = props.item.text,
		}),
		Badge = if props.item.badge ~= nil
			then React.createElement(Badge, {
				LayoutOrder = 2,
				testId = `{props.testId}--badge`,
				text = props.item.badge,
				variant = BadgeVariant.Neutral,
			})
			else nil,
	})
end

return React.memo(PaneItem)