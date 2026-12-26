local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local Enums = Foundation.Enums
local View = Foundation.View
local Button = Foundation.Button
local InputSize = Enums.InputSize

local function UserListFooter(props)
	local localization = useLocalization({ showMore = "Feature.Friends.Action.ViewMore" })

	return React.createElement(View, {
		tag = "size-full-0 auto-y padding-top-medium padding-bottom-medium",
		LayoutOrder = props.layoutOrder,
	}, {
		ShowMoreButton = if props.hasMore and props.onLoadMore
			then React.createElement(Button, {
				size = InputSize.Small,
				onActivated = props.onLoadMore,
				text = localization.showMore,
				fillBehavior = Enums.FillBehavior.Fill,
			})
			else nil,
	})
end

return UserListFooter