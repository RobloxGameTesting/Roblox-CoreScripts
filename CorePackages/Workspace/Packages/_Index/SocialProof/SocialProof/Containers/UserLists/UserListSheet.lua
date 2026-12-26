local SocialProof = script:FindFirstAncestor("SocialProof")
local parent = SocialProof.Parent

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local NavigationRodux = require(parent.NavigationRodux)
local NavigateBack = NavigationRodux.Thunks.NavigateBack
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local UserList = require(parent.UserList)
local VerticalUserList = UserList.VerticalUserList.VerticalUserList
local EntityType = UserList.Enums.EntityType
local Foundation = require(parent.Foundation)
local Button = Foundation.Button
local View = Foundation.View
local Text = Foundation.Text
local Sheet = Foundation.Sheet
local useLocalization = require(parent.Localization).Hooks.useLocalization

local snapPoints = { 0.55, 1 }

local function UserListSheet(props)
	local dispatch = useDispatch()

	local onClose = React.useCallback(function()
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.back(true)
		else
			dispatch(NavigateBack(true))
		end
	end, { dispatch })

	local localization = useLocalization({ showMore = "Feature.Friends.Action.ShowMore" })

	local entities = React.useMemo(function()
		local result = {}
		for _, id in ipairs(props.users) do
			table.insert(result, { id = tostring(id), type = EntityType.User })
		end
		return result
	end, { props.users })

	local onRowSelected = React.useCallback(function(p: string)
		if props.onUserSelected then
			props.onUserSelected(p)
		end
	end, { props.onUserSelected })

	return React.createElement(Sheet.Root, {
		onClose = onClose,
		preferCenterSheet = true,
		snapPoints = snapPoints,
	}, {
		Header = React.createElement(
			Sheet.Header,
			{ hasCloseAffordance = true },
			{
				Title = if props.title
					then React.createElement(
						View,
						{ tag = "align-x-left size-full auto-y" },
						{
							TitleText = React.createElement(Text, {
								tag = "auto-xy text-heading-small text-align-x-left content-emphasis",
								Text = props.title,
							}),
						}
					)
					else nil,
			}
		),

		Content = React.createElement(Sheet.Content, nil, {
			ListContainer = React.createElement(
				View,
				{ tag = "size-full auto-y padding-y-large" },
				{
					UserList = React.createElement(VerticalUserList, {
						entities = entities,
						onRowSelected = onRowSelected,
						initialRowCount = #props.users,
						layoutOrder = 1,
					}),
					ShowMoreButton = if props.hasMore and props.onLoadMore
						then React.createElement(Button, {
							LayoutOrder = 2,
							onActivated = props.onLoadMore,
							text = localization.showMore,
						})
						else nil,
				}
			),
		}),
	})
end

return UserListSheet