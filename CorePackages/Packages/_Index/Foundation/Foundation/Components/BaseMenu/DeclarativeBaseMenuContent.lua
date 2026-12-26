local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Dash = require(parent.Dash)
local React = require(parent.React)

local Types = require(Foundation.Components.Types)

local BaseMenuGroup = require(script.Parent.BaseMenuGroup)
local BaseMenuItem = require(script.Parent.BaseMenuItem)

local function DeclarativeBaseMenuContent(props)
	local result = React.useMemo(function()
		local result = Dash.get(props.items, { 1, "items" })
		local result2 = Dash.get(props.items, { 1, "id" })
		if result and not result2 then
			return props.items
		end
		return { { items = props.items } }
	end, { props.items })

	local menuHasLeadings = {}
	local menuHasCheck = false
	for k, v in result do
		local menuHasLeading = false
		for _, item in v.items do
			if not menuHasLeading and (item.leading ~= nil or item.icon ~= nil) then
				menuHasLeading = true
			end
			if not menuHasCheck and item.isChecked == true then
				menuHasCheck = true
			end
		end
		menuHasLeadings[k] = menuHasLeading
	end

	return React.createElement(
		React.Fragment,
		nil,
		Dash.map(result, function(p, layoutOrder: number)
			local menuHasLeading = menuHasLeadings[layoutOrder]
			return React.createElement(
				BaseMenuGroup,
				{
					key = layoutOrder,
					LayoutOrder = layoutOrder,
					title = p.title,
					menuHasLeading = menuHasLeading,
					menuHasCheck = menuHasCheck,
				},
				Dash.map(p.items, function(props, layoutOrder)
					return React.createElement(
						BaseMenuItem,
						{
							LayoutOrder = layoutOrder,
							key = props.id,
							icon = props.icon,
							leading = props.leading,
							trailing = props.trailing,
							isChecked = props.isChecked,
							isDisabled = props.isDisabled,
							text = props.text,
							onActivated = props.onActivated,
							id = props.id,
							testId = props.items and "--foundation-menu-submenu-item" or "--foundation-menu-item",
							ref = props.ref,
							menuHasLeading = menuHasLeading,
							menuHasCheck = menuHasCheck,
						},
						if props.items then React.createElement(DeclarativeBaseMenuContent, {
							items = props.items,
						}) else nil
					)
				end)
			)
		end)
	)
end

return React.memo(DeclarativeBaseMenuContent)