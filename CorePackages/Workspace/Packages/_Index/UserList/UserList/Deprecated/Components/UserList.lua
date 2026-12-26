local userList = script:FindFirstAncestor("UserList")
local parent = userList.Parent

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local View = require(parent.Foundation).View
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local AppPage = require(parent.RobloxAppEnums).AppPage
local Constants = require(userList.Common.Constants)

local UserRowWrapper = require(script.Parent.UserRowWrapper)

local function UserList(props)
	local dispatch = useDispatch()

	local onActivated = React.useCallback(function(detail: string)
		if props.onUserSelected then
			props.onUserSelected(detail)
		else
			local v = {
				name = AppPage.ProfilePlatform,
				detail = detail,
				extraProps = { profileType = Constants.PROFILE_TYPE },
			}
			if FFlagSignalsNavP3Dispatch then
				navigationCommands.down(navigationCommands.fromLegacyPage(v))
			else
				dispatch(navigateDown(v))
			end
		end
	end, { props.onUserSelected, dispatch })

	if #props.userIds == 0 then
		return nil
	end

	return React.createElement(View, {
		tag = "size-full-0 auto-y col gap-large",
		LayoutOrder = props.layoutOrder or 0,
	}, {
		UserRows = React.createElement(
			React.Fragment,
			{},
			unpack(React.useMemo(function()
				local children = {}
				for layoutOrder, userId in ipairs(props.userIds) do
					children[layoutOrder] = React.createElement(UserRowWrapper, {
						userId = userId,
						LayoutOrder = layoutOrder,
						onActivated = onActivated,
					})
				end

				return children
			end, { props.userIds }))
		),
	})
end

return UserList