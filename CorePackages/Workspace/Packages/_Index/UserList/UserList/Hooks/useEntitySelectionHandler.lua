local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local AppPage = require(parent.RobloxAppEnums).AppPage
local Enums = require(UserList.Common.Enums)
local Types = require(UserList.Common.Types)

local FFlagUserListRowSelectionOriginSource = require(UserList.Flags.FFlagUserListRowSelectionOriginSource)

local function useEntitySelectionHandler(callback, p)
	local dispatch = useDispatch()

	local callback2 = React.useCallback(function(detail: string, p2)
		if callback then
			callback(detail, p2)
		else
			local v = {
				name = AppPage.ProfilePlatform,
				detail = detail,
				extraProps = {
					profileType =
						if p2 == Enums.EntityType.Contact then Enums.EntityType.Contact else Enums.EntityType.User,
					friendshipOriginSourceType =
						if FFlagUserListRowSelectionOriginSource and p then p.friendshipOriginSourceType else nil,
				},
			}

			if FFlagSignalsNavP3Dispatch then
				navigationCommands.down(navigationCommands.fromLegacyPage(v))
			else
				dispatch(navigateDown(v))
			end
		end
	end, { callback, dispatch, p or false })

	return callback2
end

return useEntitySelectionHandler