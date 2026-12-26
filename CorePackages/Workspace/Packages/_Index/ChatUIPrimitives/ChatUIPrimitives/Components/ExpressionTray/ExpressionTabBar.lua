local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)
local createNextOrder = ReactUtils.createNextOrder

local function ExpressionTabBar(props)
	local tokens = Foundation.Hooks.useTokens()
	local flag = #props.tabs > 1
	local children = {}
	for layoutOrder, tab in props.tabs do
		local isActiveTab = tab.id == props.activeTabId
		local contentemphasis = isActiveTab or not flag
		children["Tab_" .. tab.id] = React.createElement(Foundation.View, {
			LayoutOrder = layoutOrder,
			testId = "expressionTab_" .. tab.id,
			tag = "auto-xy padding-x-small",

			stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
			onActivated = function()
				props.onTabActivated(tab.id)
			end,

			selection = if props.focusNavEnabled and not flag then { Selectable = false } else nil,
		}, {
			Label = React.createElement(Foundation.Text, {
				Text = tab.text,
				tag = {
					["auto-xy text-label-medium"] = true,
					["content-emphasis"] = contentemphasis,
					["content-muted"] = not contentemphasis,
				},
			}),
			Indicator = if isActiveTab and flag
				then React.createElement(Foundation.View, {
					testId = "presetTabIndicator",
					tag = "anchor-bottom-center",
					Position = UDim2.new(0.5, 0, 1, 0),
					Size = UDim2.new(1, 0, 0, 2),
					backgroundStyle = { Color3 = tokens.Color.Content.Emphasis.Color3, Transparency = 0 },
				})
				else nil,
		})
	end

	local nextOrder = createNextOrder()
	return React.createElement(Foundation.View, {
		LayoutOrder = props.LayoutOrder,
		tag = "row align-y-center gap-small size-full-0 auto-y padding-small",
	}, {
		Tabs = React.createElement(Foundation.View, {
			LayoutOrder = nextOrder(),
			tag = "row gap-medium auto-xy",
		}, children),
		Spacer = React.createElement(Foundation.View, {
			LayoutOrder = nextOrder(),
			tag = "grow auto-y",
		}),
		Keyboard = if props.showKeyboardButton ~= false
			then React.createElement(Foundation.IconButton, {
				LayoutOrder = nextOrder(),
				testId = "expressionTrayKeyboardButton",
				icon = {
					name = "keyboard",
					variant = "Regular",
				},
				variant = Foundation.Enums.ButtonVariant.Utility,
				size = Foundation.Enums.InputSize.Small,
				isCircular = true,
				isDisabled = false,
				onActivated = props.onKeyboardActivated,
			})
			else nil,
	})
end

return React.memo(ExpressionTabBar)