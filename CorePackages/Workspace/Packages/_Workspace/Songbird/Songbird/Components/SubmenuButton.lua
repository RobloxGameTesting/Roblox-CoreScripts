local Songbird = script:FindFirstAncestor("Songbird")

local Cryo = require(Songbird.Parent.Cryo)
local React = require(Songbird.Parent.React)
local Foundation = require(Songbird.Parent.Foundation)
local ReactUtils = require(Songbird.Parent.ReactUtils)

local useCallback = React.useCallback
local createNextOrder = ReactUtils.createNextOrder
local useTokens = Foundation.Hooks.useTokens

local v = { iconSize = Foundation.Enums.IconSize.Medium }

local function SubmenuButton(props)
	local joined = Cryo.Dictionary.join(v, props)
	local nextOrder = createNextOrder()
	local tokens = useTokens()

	local onStateChanged = useCallback(
		function(p)
			if p == Foundation.Enums.ControlState.Pressed and joined.onActivated then
				joined.onActivated()
			end
		end,
		{ joined.onActivated }
	)

	return React.createElement(Foundation.View, {
		tag = "size-full-0 auto-y row gap-small padding-small align-y-center radius-medium",
		onStateChanged = onStateChanged,
		LayoutOrder = joined.LayoutOrder,
	}, {
		Icon = if joined.icon
			then React.createElement(Foundation.Icon, {
				name = joined.icon,
				size = joined.iconSize,
				style = tokens.Color.Content.Emphasis,
				LayoutOrder = nextOrder(),
			})
			else nil,

		Text = React.createElement(Foundation.Text, {
			tag = "auto-xy content-default text-label-large",
			Text = joined.text,
			LayoutOrder = nextOrder(),
		}),
	})
end

return SubmenuButton