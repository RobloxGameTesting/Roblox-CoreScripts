local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local React = require(parent.React)

local HeaderBarSlot = require(Foundation.Enums.HeaderBarSlot)
local IconButton = require(Foundation.Components.IconButton)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local constants = require(Foundation.Components.HeaderBar.constants)
local useHeaderBarContext = require(Foundation.Components.HeaderBar.useHeaderBarContext)
local useTokens = require(Foundation.Providers.Style.useTokens)

local function HeaderBarActions(props)
	local headerBarContext = useHeaderBarContext()
	local tokens = useTokens()

	local layoutOrder, padding = React.useMemo(function()
		if headerBarContext.slot == HeaderBarSlot.Leading then
			return constants.LEADING_ACTIONS_LAYOUT_ORDER, { left = UDim.new(0, -tokens.Size.Size_200) }
		elseif headerBarContext.slot == HeaderBarSlot.Trailing then
			return constants.TRAILING_ACTIONS_LAYOUT_ORDER, { right = UDim.new(0, -tokens.Size.Size_200) }
		end
		return nil, nil
	end, { headerBarContext.slot, tokens.Size.Size_200 })

	local children = {}
	for layoutOrder2, action in props.actions do
		children[tostring(action.id)] = React.createElement(IconButton, {
			icon = action.icon,
			onActivated = action.onActivated,
			LayoutOrder = layoutOrder2,
			testId = `{headerBarContext.testId}--actions--{action.id}`,
		})
	end

	return React.createElement(View, {
		tag = "row align-y-center shrink gap-small auto-xy",
		padding = padding,
		LayoutOrder = layoutOrder,
		testId = `{headerBarContext.testId}--actions`,
	}, children)
end

return React.memo(HeaderBarActions)