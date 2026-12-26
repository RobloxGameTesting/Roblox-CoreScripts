local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local React = require(parent.React)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local PeekView = require(parent.PeekView)
local PeekViewWithTopBar = PeekView.PeekViewWithTopBar
local PeekViewState = PeekView.PeekViewState
local RoactUtils = require(parent.RoactUtils)
local NavigationRodux = require(parent.NavigationRodux)
local NavigateBack = NavigationRodux.Thunks.NavigateBack
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local UserList2 = require(script.Parent.UserList)
local Foundation = require(parent.Foundation)
local Button = Foundation.Button
local useTopBarHeight = RobloxAppHooks.useTopBarHeight
local UserListPeekViewTopBar = require(script.Parent.UserListPeekViewTopBar)
local View = Foundation.View
local Text = Foundation.Text
local useLocalization = require(parent.Localization).Hooks.useLocalization

local function UserListPeekView(props)
	local udim = UDim.new(0.55, 0)
	local topBarHeight = useTopBarHeight()
	local dispatch = useDispatch()

	local navigateBack = React.useCallback(function()
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.back(true)
		else
			dispatch(NavigateBack(true))
		end
	end, { dispatch })

	local onViewStateChanged = React.useCallback(function(p, _, _)
		if p == PeekViewState.Closed then
			navigateBack()
		end
	end, { navigateBack })

	local localization = useLocalization({ showMore = "Feature.Friends.Action.ShowMore" })

	return React.createElement(PeekViewWithTopBar, {
		briefViewContentHeight = udim,
		fullViewContentHeight = UDim.new(1, -topBarHeight),
		onViewStateChanged = onViewStateChanged,
		topBarHeight = topBarHeight,
		topBarSlot = React.createElement(UserListPeekViewTopBar, { navigateBack = navigateBack }),

		contentSlot = React.createElement(View, {
			Size = UDim2.new(1, 0, 1, -topBarHeight),
			tag = "auto-y align-x-center col padding-top-xlarge padding-x-xlarge padding-bottom-large gap-large",
		}, {
			Title = if props.title
				then React.createElement(Text, {
					LayoutOrder = 1,
					tag = "text-heading-small size-full-0 text-align-x-left content-emphasis auto-y",
					Text = props.title,
				})
				else nil,

			UserList = React.createElement(UserList2, {
				userIds = props.users,
				onUserSelected = props.onUserSelected,
				layoutOrder = 2,
			}),
			ButtonContainer = React.createElement(
				View,
				{
					LayoutOrder = 3,
					tag = "size-full-0 auto-y align-x-center col padding-top-xlarge padding-x-xlarge padding-bottom-large gap-large",
				},
				{
					ShowMoreButton = if props.hasMore and props.onLoadMore
						then React.createElement(Button, {
							onActivated = props.onLoadMore,
							text = localization.showMore,
						})
						else nil,
				}
			),
		}),
	})
end

return UserListPeekView