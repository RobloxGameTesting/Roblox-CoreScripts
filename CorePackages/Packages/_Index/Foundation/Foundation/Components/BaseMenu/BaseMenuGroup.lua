local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local BaseMenuContext = require(script.Parent.BaseMenuContext)
local BaseMenuDivider = require(script.Parent.BaseMenuDivider)
local BaseMenuTitleItem = require(script.Parent.BaseMenuTitleItem)
local View = require(Foundation.Components.View)

local bySize = {
	XSmall = "padding-xsmall",
	Small = "padding-small",
	Medium = "padding-small",
	Large = "padding-small",
}

local function BaseMenuGroup(props)
	local baseMenu = React.useContext(BaseMenuContext)
	local layoutOrder = props.LayoutOrder
	return React.createElement(React.Fragment, nil, {
		Divider = if layoutOrder ~= 1
			then React.createElement(BaseMenuDivider, { LayoutOrder = layoutOrder * 2 - 1 })
			else nil,

		Group = React.createElement(View, {
			LayoutOrder = layoutOrder * 2,
			tag = `col gap-xxsmall size-full-0 auto-y {bySize[baseMenu.size]}`,
		}, {
			Title = if props.title
				then React.createElement(BaseMenuTitleItem, {
					text = props.title,
					size = baseMenu.size,
					menuHasLeading = props.menuHasLeading,
					menuHasCheck = props.menuHasCheck,
				})
				else nil,

			Items = React.createElement(React.Fragment, nil, props.children),
		}),
	})
end

return BaseMenuGroup