local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local Constants = require(ProfilePlatform.Common.Constants)

local React = require(parent.React)
local UserList = require(parent.UserList)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useNavigationProps = require(parent.RobloxAppNavigation).useNavigationProps
local RobloxAppHooks = require(parent.RobloxAppHooks)
local RoactUtils = require(parent.RoactUtils)
local InputUi = require(parent.InputUi)
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local AppPage = require(parent.RobloxAppEnums).AppPage
local Enums = require(ProfilePlatform.Common.Enums)
local TextKeys = require(ProfilePlatform.Common.TextKeys)

local UserListViewAdaptor = UserList.Components.UserListViewAdaptor
local useScreenSize = RobloxAppHooks.useScreenSize
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local getSafeAreaSize = InputUi.getSafeAreaSize
local useProfileCardWidth = require(ProfilePlatform.Hooks.useProfileCardWidth)
local hooksUseProfileCardWidth = require(parent.ProfilePlatformCommon).Hooks.useProfileCardWidth
local useProfileFormFactor = require(ProfilePlatform.Hooks.useProfileFormFactor)
local FFlagProfilePlatformNewProfileHeader = require(parent.SharedFlags).FFlagProfilePlatformNewProfileHeader

local FFlagSwitchProfileWidthHookToSocialCommon = require(parent.SharedFlags).FFlagSwitchProfileWidthHookToSocialCommon
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local FFlagMutualConnectionsListPagination = require(parent.SharedFlags).FFlagMutualConnectionsListPagination
local FFlagEnableSplitPane = require(parent.SharedFlags).FFlagEnableSplitPane
local SplitPane = if FFlagEnableSplitPane then require(parent.SplitPane) else nil
local useSignalState = require(parent.SignalsReact).useSignalState
local Display = require(parent.Display)
local FFlagSocialTabsPageDockedPanelSafeArea = require(parent.SharedFlags).FFlagSocialTabsPageDockedPanelSafeArea

local function MutualConnectionList(_)
	local dispatch = useDispatch()
	local navigationProps = useNavigationProps(function(_, p)
		return { mutualFriendIds = p.mutualFriendIds }
	end)

	local screenSize = useScreenSize()
	local result = useSelector(function(p)
		return p.GlobalGuiInset
	end)
	local safeAreaSize = getSafeAreaSize(screenSize, result)

	local isWide
	if FFlagProfilePlatformNewProfileHeader then
		isWide = useProfileFormFactor().formFactor == Enums.ProfileFormFactor.Wide
	else
		isWide = false
	end

	local v
	if FFlagProfilePlatformNewProfileHeader then
		v = if FFlagSwitchProfileWidthHookToSocialCommon
			then hooksUseProfileCardWidth()
			else useProfileCardWidth(isWide)
	else
		v = math.min(safeAreaSize.X.Offset, Constants.MAXIMUM_CONTAINER_WIDTH)
	end
	local ratio = v / safeAreaSize.X.Offset

	local flag = false
	if FFlagEnableSplitPane then
		local store = SplitPane.SplitPaneStore.getStore()
		local signalState = useSignalState(store.getSupportPaneModeIfActive)
		flag = signalState ~= nil and SplitPane.SplitPaneVariant.getProfileSplitPaneEligibility(signalState) ~= nil
	end

	local xScale = ratio
	if FFlagEnableSplitPane and flag then
		xScale = 1
	end

	local signalState
	if FFlagSocialTabsPageDockedPanelSafeArea then
		signalState = useSignalState(Display.GetDisplayStore().getDeviceSafePadding)
	end

	local wideModePeekViewLayout = {
		position = if FFlagSocialTabsPageDockedPanelSafeArea
			then UDim2.new(1, signalState.right, 0, -signalState.top)
			else UDim2.fromScale(1, 0),
		size = if FFlagSocialTabsPageDockedPanelSafeArea
			then UDim2.new(
				if flag then 1 else 0,
				if flag then signalState.right else v,
				1,
				signalState.top + signalState.bottom
			)
			else UDim2.fromScale(xScale, 1),
		anchorPoint = Vector2.new(1, 0),
	}

	local mutualFriendIds = navigationProps.mutualFriendIds
	local v2 = if FFlagMutualConnectionsListPagination then mutualFriendIds else nil
	local v3
	local callback
	if FFlagMutualConnectionsListPagination then
		local state, setState = React.useState(25)

		React.useEffect(function()
			setState(25)
		end, { mutualFriendIds })

		callback = React.useCallback(function()
			setState(function(x: number)
				return math.min(x + 25, #mutualFriendIds)
			end)
		end, { mutualFriendIds })

		v2 = React.useMemo(function()
			if state < #mutualFriendIds then
				local mutualFriendIds2 = {}
				for i = 1, state do
					table.insert(mutualFriendIds2, mutualFriendIds[i])
				end
				return mutualFriendIds2
			end
			return mutualFriendIds
		end, { mutualFriendIds, state })

		v3 = state < #mutualFriendIds
	end

	local localization = useLocalization({
		mutualConnections = {
			TextKeys.MutualConnectionsTitle,
			numConnections = #mutualFriendIds,
		},
		mutualConnection = TextKeys.MutualConnectionTitle,
	})

	if #mutualFriendIds == 0 then
		return nil
	end

	local title = if #mutualFriendIds == 1 then localization.mutualConnection else localization.mutualConnections

	return React.createElement(UserListViewAdaptor, {
		users = if FFlagMutualConnectionsListPagination then v2 else mutualFriendIds,
		title = title,
		wideModePeekViewLayout = wideModePeekViewLayout,
		onUserSelected = function(detail)
			local v = {
				name = AppPage.ProfilePlatform,
				detail = detail,
				extraProps = {
					profileType = Enums.ProfileTypes.User,
					source = Enums.Sources.MutualConnectionsList,
				},
			}
			if FFlagSignalsNavP3Dispatch then
				navigationCommands.down(navigationCommands.fromLegacyPage(v))
			else
				dispatch(navigateDown(v))
			end
		end,
		hasMore = if FFlagMutualConnectionsListPagination then v3 else nil,
		onLoadMore = if FFlagMutualConnectionsListPagination then callback else nil,
	})
end

return MutualConnectionList