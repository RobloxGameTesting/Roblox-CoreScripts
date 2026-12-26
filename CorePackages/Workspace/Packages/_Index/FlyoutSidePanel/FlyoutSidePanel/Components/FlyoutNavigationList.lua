local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens

local FlyoutNavigationItem = require(script.Parent.FlyoutNavigationItem)

local function FlyoutNavigationList(props)
	local tokens = useTokens()
	local children = React.useMemo(function()
		local children = {
			ListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, tokens.Gap.Small),
			}),
		}
		for layoutOrder, navigationItem in ipairs(props.navigationItems) do
			if navigationItem and navigationItem.textKey then
				children[navigationItem.itemType] = React.createElement(FlyoutNavigationItem, {
					item = navigationItem,
					layoutOrder = layoutOrder,
					closeDrawer = props.closeDrawer,
					buildCreatorWebNavUrl = props.buildCreatorWebNavUrl,
				})
			end
		end
		return children
	end, { props.navigationItems, props.buildCreatorWebNavUrl, props.closeDrawer, tokens.Gap.Small })

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
	}, children)
end

return FlyoutNavigationList