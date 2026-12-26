local SocialProof = script:FindFirstAncestor("SocialProof")
local parent = SocialProof.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local RoactUtils = require(parent.RoactUtils)

local UserList = require(parent.UserList)
local VerticalUserList = UserList.VerticalUserList.VerticalUserList
local EntityType = UserList.Enums.EntityType

local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local navigateBack = require(parent.NavigationRodux).Thunks.NavigateBack
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local AppPage = require(parent.RobloxAppEnums).AppPage

local Sheet = Foundation.Sheet
local View = Foundation.View
local Text = Foundation.Text

local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useTokens = Foundation.Hooks.useTokens
local useNavigationProps = require(parent.RobloxAppNavigation).useNavigationProps

local Dash = require(parent.Dash)

local snapPoints = { 0.7 }

local function SocialProofVerticalUserListSheet()
	local dispatch = useDispatch()
	local navigationProps = useNavigationProps(function(_, p)
		return {
			userIds = p.userIds,
			title = p.title,
		}
	end)

	local tokens = useTokens()

	local title = navigationProps.title

	local entities = React.useMemo(function()
		return Dash.map(navigationProps.userIds, function(id)
			return {
				id = tostring(id),
				type = EntityType.User,
			}
		end)
	end, { navigationProps.userIds })

	local onRowSelected = React.useCallback(function(detail: string, _)
		local v = {
			name = AppPage.ProfilePlatform,
			detail = detail,
			extraProps = { profileType = EntityType.User },
		}
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.back(true)
			navigationCommands.down(navigationCommands.fromLegacyPage(v), true)
		else
			dispatch(navigateBack(true))
			dispatch(navigateDown(v, true))
		end
	end, { dispatch, navigateBack, navigateDown })

	local onClose = React.useCallback(function(p)
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.back(p)
		else
			dispatch(navigateBack(p))
		end
	end, { dispatch, navigateBack })

	return React.createElement(Sheet.Root, {
		preferCenterSheet = true,
		onClose = onClose,
		snapPoints = snapPoints,
	}, {
		Header = React.createElement(
			Sheet.Header,
			{ hasCloseAffordance = true },
			{
				Title = React.createElement(
					View,
					{ tag = "size-full auto-xy align-x-center" },
					{
						TitleText = React.createElement(Text, {
							tag = "auto-xy text-align-x-left",
							Text = title,
							fontStyle = tokens.Typography.HeadingSmall,
							textStyle = tokens.Color.Content.Emphasis,
							RichText = true,
						}),
					}
				),
			}
		),
		Content = React.createElement(Sheet.Content, nil, {
			UserListContainer = React.createElement(
				View,
				{ tag = "size-full auto-y" },
				{
					UserList = React.createElement(VerticalUserList, {
						entities = entities,
						onRowSelected = onRowSelected,
						initialRowCount = #navigationProps.userIds,
					}),
				}
			),
		}),
	})
end

return SocialProofVerticalUserListSheet