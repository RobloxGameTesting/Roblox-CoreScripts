local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local dependencies = require(FriendsLanding.dependencies)
local parent = FriendsLanding.Parent
local React = require(parent.React)
local AppCommonLib = require(parent.AppCommonLib)
local Roact = require(parent.Roact)
local UIBlox = dependencies.UIBlox
local useNavigation = require(parent.Navigation).useNavigation
local useDesignTokens = require(parent.Style).useDesignTokens
local useTokens = require(parent.Foundation).Hooks.useTokens
local useUiModeInfo = require(parent.RobloxAppHooks).useUiModeInfo
local useScreenSize = require(parent.RobloxAppHooks).useScreenSize
local UiMode = require(parent.RobloxAppEnums).UiMode
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local InputHandlers = require(parent.InputHandlers)
local PlayerContextualMenu = require(parent.PlayerContextualMenu)
local dependencyArray = require(parent.RoactUtils).Hooks.dependencyArray
local useLocalization = require(parent.Localization).Hooks.useLocalization
local CollectionGrid = require(parent.CollectionViews).CollectionGrid
local HorizontalPageMargin = UIBlox.App.Container.HorizontalPageMargin
local getPageMargin = UIBlox.App.Container.getPageMargin

local SocialCommon = require(parent.SocialCommon)
local convertUserPresenceTypeToString = SocialCommon.Utils.convertUserPresenceTypeToString

local useFocusGuiObject = dependencies.useFocusGuiObject
local FriendsLandingContext = require(FriendsLanding.FriendsLandingContext)

local FriendsLandingAnalytics = require(FriendsLanding.FriendsLandingAnalytics)

local refreshScrollingFrame = dependencies.SocialLibraries.Components.RefreshScrollingFrame

local GridMetrics = UIBlox.App.Grid.GridMetrics

local EnumScreens = require(FriendsLanding.EnumScreens)
local filterStates = require(FriendsLanding.Friends.filterStates)
local ButtonClickEvents = require(FriendsLanding.FriendsLandingAnalytics.ButtonClickEvents)
local Constants = require(FriendsLanding.Common.Constants)
local useAnimatedScrollToSelection = require(parent.RobloxAppHooks).useAnimatedScrollToSelection
local useSignalState = require(parent.SignalsReact).useSignalState
local Display = require(parent.Display)
local useFocusOnMount = require(parent.FocusNavigationUtils).useFocusOnMount

local FilterByButton = require(FriendsLanding.Components.FilterByButton)
local FriendTile = require(FriendsLanding.Components.FriendTile)
local EmptyResultsView = require(FriendsLanding.Components.EmptyResultsView)
local NoFriendsView = require(FriendsLanding.Components.NoFriendsView)
local isFromConnectionsHub = require(FriendsLanding.Navigator.isFromConnectionsHub)
local TrustedFriendCandidatesHost = require(FriendsLanding.Components.TrustedFriendCandidatesHost)

local AmpApiProvider = require(parent.AmpUpsell).AmpApiProvider
local AmpUpsell = require(parent.AmpUpsell)
local AccessResponseEnum = AmpUpsell.AmpEnums.AccessResponseEnum

local Button = UIBlox.App.Button.Button
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local useTextSizeOffset = UIBlox.Core.Style.useTextSizeOffset

local AppPage = require(parent.RobloxAppEnums).AppPage

local UserList = require(parent.UserList)
local UserListLayoutAdaptor = UserList.UserListLayoutAdaptor
local LayoutMode = UserList.Enums.LayoutMode

local function onFewestInteractionsSelection() end
local FFlagFixScalingOnFriendsLanding = require(FriendsLanding.Flags.FFlagFixScalingOnFriendsLanding)
local FFlagFriendsPageUserListCtaEnabled = require(FriendsLanding.Flags.FFlagFriendsPageUserListCtaEnabled)
local FriendsLandingCtaConfig
if FFlagFriendsPageUserListCtaEnabled then
	FriendsLandingCtaConfig = require(FriendsLanding.Common.FriendsLandingCtaConfig)
end
local FFlagConnectionManagementChips = require(parent.SharedFlags).FFlagConnectionManagementChips
local FFlagLogFriendsFilterPillType = require(FriendsLanding.Flags.FFlagLogFriendsFilterPillType)
local useThemeBackground = require(parent.ThemeBackground).useThemeBackground
local FFlagFixFriendsListGapInConnectionsHub = require(FriendsLanding.Flags.FFlagFixFriendsListGapInConnectionsHub)
local FFlagFriendsPageAlwaysOpenPPV = require(parent.SharedFlags).FFlagFriendsPageAlwaysOpenPPV
local FFlagFriendsPageUserListEnabled = require(parent.SharedFlags).FFlagFriendsPageUserListEnabled
local FFlagTrustedFriendStarEnabled = require(parent.SharedFlags).FFlagTrustedFriendStarEnabled

local configs = if FFlagTrustedFriendStarEnabled then { showInsignia = true } else nil
local FFlagExtendScrollingFramesBySafeInsets = require(parent.SharedFlags).FFlagExtendScrollingFramesBySafeInsets
local FStringIsUserInTcEligibleCountryAmpFeature = require(parent.SharedFlags).FStringIsUserInTcEligibleCountryAmpFeature
local FStringCanAccessTrustedContactsAmpNameSpace = require(parent.SharedFlags).FStringCanAccessTrustedContactsAmpNameSpace
local FFlagTrustedFriendCandidatesSection = require(parent.SharedFlags).FFlagTrustedFriendCandidatesSection

local FFlagTrustedFriendCandidatesSectionIxpEnabled = require(FriendsLanding.Flags.FFlagTrustedFriendCandidatesSectionIxpEnabled)
local FFlagFriendsLandingRefreshKeepsFilter = require(parent.SharedFlags).FFlagFriendsLandingRefreshKeepsFilter

local FFlagFriendsDeepLinkScrollToCandidates = require(parent.SharedFlags).FFlagFriendsDeepLinkScrollToCandidates
local pageSections = require(FriendsLanding.Friends.pageSections)
local useScrollToTargetOnce = require(parent.RobloxAppHooks).useScrollToTargetOnce
local Responsive = require(parent.Responsive)

local options = {
	dampingRatio = 1,
	frequency = 2,
}

local function FriendsLandingPage(props)
	local localization = useLocalization({
		pageError = "CommonUI.Messages.Response.PageError",
		successText = "Feature.Friends.Action.FriendRemoved",
		errorText = "Feature.Toast.NetworkingError.SomethingIsWrong",
		friends = "CommonUI.Features.Label.Friends",
		showMore = "Feature.Friends.Action.ViewMore",
	})
	local context = React.useContext(FriendsLandingContext.Context)
	local analytics = React.useContext(FriendsLandingAnalytics.Context)
	local navigation = useNavigation()

	local designTokens = useDesignTokens()
	local uiModeInfo = useUiModeInfo()
	local tokens = if FFlagFixScalingOnFriendsLanding then useTokens() else nil
	local focusGuiObject = useFocusGuiObject()

	local pageMargin = getPageMargin(useScreenSize().X)
	local isTenFoot = uiModeInfo.uiMode == UiMode.TenFoot

	local isCursor = FocusNavigationUtils.useLastInputMode() == "Cursor"
	local result = InputHandlers.onRelease(function(object)
		object:cancel()
		navigation.navigate(AppPage.UserSearch, { shouldShowUserSearchLandingPage = true })
	end)

	local eventHandler = ReactFocusNavigation.useEventHandler(FocusNavigationEventNameEnum.Search, result)

	local size_ = if isTenFoot then designTokens.Size.Size_1600 else designTokens.Size.Size_2000
	local textSizeOffset = useTextSizeOffset()
	local sum = size_ + textSizeOffset * 3

	local state, setState
	if FFlagConnectionManagementChips then
		state, setState = React.useState(false)
	end

	React.useEffect(function()
		analytics:pageMountingTimeReport()
		if
			FFlagConnectionManagementChips
			and AmpApiProvider.upsellFeatureAccess(
				FStringIsUserInTcEligibleCountryAmpFeature,
				{},
				FStringCanAccessTrustedContactsAmpNameSpace
			).access == AccessResponseEnum.Granted
		then
			setState(true)
		end
	end, {})

	local fn = if FFlagFriendsPageAlwaysOpenPPV
		then nil
		else React.useCallback(function(data)
			return function()
				context.openPlayerContextualMenu({
					subjectUserId = data.id,
					robloxFriendshipStatus = Enum.FriendStatus.Friend,
					subjectPresence = {
						locationString = data.lastLocation,
						locationPlaceId = data.placeId,
						locationRootPlaceId = data.rootPlaceId,
						locationUniverseId = data.universeId,
						status = convertUserPresenceTypeToString(data.userPresenceType),
					},
					friendshipOriginSourceType = nil,
				})
			end
		end, { context.openPlayerContextualMenu })

	local openPlayerProfileHandle = React.useCallback(function(friendId, p: number, p2)
		if not FFlagFriendsPageAlwaysOpenPPV and isTenFoot and fn then
			return fn(p2)()
		end

		analytics:navigate(EnumScreens.ViewUserProfile)
		analytics:buttonClick(ButtonClickEvents.PlayerTile, {
			friendId = friendId,
			position = p - 1,
			subpage = "peekView",
			page = "playerProfile",
		})

		context.openProfilePeekView(friendId, { source = Constants.FriendsLandingPageSourceName })
	end, {
		analytics,
		fn,
		isTenFoot,
	})

	local function pageLoadingTimeReport()
		analytics:pageLoadingTimeReport()
	end

	local renderItem = React.useCallback(function(user, layoutOrder)
		return React.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			LayoutOrder = layoutOrder,
		}, {
			tile = React.createElement(FriendTile, {
				user = user,
				index = layoutOrder,
				openPlayerProfileHandle = openPlayerProfileHandle,
				pageLoadingTimeReport = pageLoadingTimeReport,
				selected = layoutOrder == props.selectedItemIndex,
				focusGuiObject = focusGuiObject,
			}),
		}), "FriendTile"
	end, {
		props.selectedItemIndex,
		isTenFoot,
		openPlayerProfileHandle,
	})

	local getItemHeight = React.useCallback(function(x: number)
		return x + sum
	end, dependencyArray(sum, textSizeOffset))

	local callback = React.useCallback(function()
		analytics:buttonClick(ButtonClickEvents.FriendFilterPill)
		navigation.navigate(EnumScreens.FilterByModal, {
			onFewestInteractionsSelection = onFewestInteractionsSelection,
			friendCount = props.totalFriendCount,
		})
	end, dependencyArray(navigation, analytics))

	local v = if FFlagConnectionManagementChips
		then React.useCallback(function(p: string)
			if FFlagLogFriendsFilterPillType then
				analytics:buttonClick(ButtonClickEvents.FriendFilterPill, { filter = p })
			else
				analytics:buttonClick(ButtonClickEvents.FriendFilterPill)
			end
			context.setFilterKeys(p)
		end, dependencyArray(analytics, context.setFilterKeys))
		else nil

	local v2 = if FFlagTrustedFriendCandidatesSection or FFlagTrustedFriendCandidatesSectionIxpEnabled
		then React.useMemo(function()
			return context.filter == filterStates.Trusted and (props.totalFriendCount or 0) > 0 and state == true
		end, { context.filter, props.totalFriendCount, state })
		else nil

	if FFlagTrustedFriendCandidatesSectionIxpEnabled then
		TrustedFriendCandidatesHost.useTrustedFriendCandidatesExposureLogging(v2)
	end

	local refreshSignal = if FFlagFriendsLandingRefreshKeepsFilter and FFlagTrustedFriendCandidatesSection
		then React.useMemo(function()
			return AppCommonLib.Signal.new()
		end, {})
		else nil

	local refresh = React.useCallback(function()
		analytics:pageLoaded()
		if FFlagFriendsLandingRefreshKeepsFilter then
			if refreshSignal then
				refreshSignal:fire()
			end
		else
			context.setFilterKeys(filterStates.All)
		end

		return context.refreshPage({
			errorMessage = localization.pageError,
			onResolve = function()
				analytics:pageLoadedWithArgs()
			end,
		})
	end, dependencyArray(context.refreshPage, localization, analytics, context.setFilterKeys, refreshSignal))

	local openAddFriendsPage = React.useCallback(function()
		analytics:buttonClick(ButtonClickEvents.AddFriendsNoFriendsEmptyView)
		analytics:navigate(EnumScreens.AddFriends)
		navigation.navigate(AppPage.CoHubAddConnections)
	end, dependencyArray(analytics, navigation))

	local len = props.friends and #props.friends or 0
	local totalFriendCount = props.totalFriendCount or 0
	local flag = totalFriendCount == 0
	local flag2 = len == 0 and totalFriendCount > 0
	local hasMore = props.fetchMoreFriends
		and not flag
		and not flag2
		and (not context.filter or context.filter == filterStates.All)

	local callback2 = React.useCallback(function()
		if props.fetchMoreFriends then
			props.fetchMoreFriends()
		end
	end, { props.fetchMoreFriends })

	local verticalPadding = if isTenFoot then 24 else 12
	local state2, setState2 = React.useState(100)
	local gridViewItemMetrics, gridHorizontalSpacing

	if isTenFoot then
		gridViewItemMetrics = designTokens.LuaApps.FriendsLanding.FriendsLandingPage.GridViewItemMetrics
		gridHorizontalSpacing = designTokens.LuaApps.FriendsLanding.FriendsLandingPage.GridHorizontalSpacing
	else
		gridViewItemMetrics = {
			minimumItemsPerRow = 2,
			minimumItemWidth = if FFlagFixScalingOnFriendsLanding then 176 * tokens.Config.UI.Scale else 176,
		}

		gridHorizontalSpacing = 12
	end

	local customMetricsGetter = React.useMemo(function()
		return GridMetrics.makeCustomMetricsGetter(gridViewItemMetrics)
	end, { gridViewItemMetrics })

	local result2 = React.useMemo(function()
		return customMetricsGetter(state2, gridHorizontalSpacing)
	end, { customMetricsGetter })

	local onContainerSizeChanged = React.useCallback(function(vector2: Vector2)
		setState2(vector2.X)
	end, {})

	local ref
	if FFlagFriendsDeepLinkScrollToCandidates then
		ref = React.useRef(nil)
	else
		ref = React.useRef({})
	end
	local scrollAnimationConfig = designTokens.LuaApps.App.Page.ScrollAnimationConfig

	local canvasPosition, v3, fn2 = useAnimatedScrollToSelection(
		Enum.ScrollingDirection.Y,
		0,
		designTokens.Size.Size_2000,
		scrollAnimationConfig
	)

	local ref2 = if FFlagFriendsDeepLinkScrollToCandidates then React.useRef(nil) else nil

	if FFlagFriendsDeepLinkScrollToCandidates then
		local scrollTo = React.useCallback(function(a, b)
			if fn2 then
				fn2(a, b, options)
			end
		end, { fn2 })

		local isDirectional = Responsive.usePreferredInput() == Responsive.Input.Directional
		useScrollToTargetOnce({
			enabled = context.initialSection ~= nil and not isDirectional,
			ready = props.initialFriendsLoading ~= true,
			scrollingFrameRef = ref,
			targetRef = ref2,
			scrollTo = scrollTo,
		})
	end

	local v4 = if isTenFoot then (if flag or flag2 or isCursor then 8 else 1000) else 8

	local signalState
	if FFlagExtendScrollingFramesBySafeInsets then
		signalState = useSignalState(Display.GetDisplayStore().getDeviceSafePadding)
	end

	local yOffset = v4 + (if FFlagExtendScrollingFramesBySafeInsets then signalState.bottom else 0)

	local fromConnectionsHub = isFromConnectionsHub(navigation)
	local hasThemeBackground = useThemeBackground() ~= nil

	local TOP_BAR_HEIGHT = if FFlagFixFriendsListGapInConnectionsHub then 0 else Constants.TOP_BAR_HEIGHT
	local yOffset2 = -TOP_BAR_HEIGHT + (if FFlagExtendScrollingFramesBySafeInsets then signalState.bottom else 0)

	local containerRef = useFocusOnMount()

	local renderRow = if FFlagFriendsPageUserListEnabled
		then React.useCallback(function(createRow, user, index)
			return React.createElement(FriendTile, {
				user = user,
				createRow = createRow,
				index = index,
				openPlayerProfileHandle = openPlayerProfileHandle,
				pageLoadingTimeReport = pageLoadingTimeReport,
			})
		end, { pageLoadingTimeReport, openPlayerProfileHandle })
		else nil

	return React.createElement("Frame", {
		[Roact.Ref] = eventHandler,
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = if fromConnectionsHub then nil else designTokens.LuaApps.App.Page.BackgroundColor,
		BackgroundTransparency =
			if fromConnectionsHub or hasThemeBackground then 1 else designTokens.LuaApps.App.Page.BackgroundTransparency,
	}, {
		HorizontalPageMargin = React.createElement(HorizontalPageMargin, {
			Size = UDim2.fromScale(1, 1),
			backgroundTransparency = 1,
		}, {
			Padding = React.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, pageMargin),
				PaddingRight = UDim.new(0, pageMargin),
			}),
			scrollView = React.createElement(refreshScrollingFrame, {
				scrollingElementProps = {
					Size = UDim2.new(1, 0, 1, yOffset2),
					BackgroundTransparency = 1,
					ScrollingDirection = Enum.ScrollingDirection.Y,
					ScrollBarThickness = 0,
					CanvasSize = UDim2.new(1, 0, 0, 0),
					AutomaticCanvasSize = Enum.AutomaticSize.XY,
					CanvasPosition = canvasPosition,
					[Roact.Event.SelectionChanged] = v3,
					Selectable = false,
				},
				[Roact.Ref] = ref,
				refresh = refresh,
				usesBuilderIcon = true,
			}, {
				UISizeConstraint = if FFlagFriendsPageUserListEnabled
					then React.createElement("UISizeConstraint", {
						MaxSize = Vector2.new(640, math.huge),
					})
					else nil,

				layout = React.createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = Enum.FillDirection.Vertical,
				}),

				pulldownSpacing = React.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, 1),
					LayoutOrder = 0,
					BackgroundTransparency = 1,
				}) or nil,
				filterByButton = React.createElement(FilterByButton, {
					analytics = analytics,
					filter = context.filter,
					friendCount = if context.filter == filterStates.All then totalFriendCount else len,
					isDisabled = totalFriendCount == 0,
					layoutOrder = 2,
					onActivated = if FFlagConnectionManagementChips then v else callback,

					maxWidth = if FFlagConnectionManagementChips then 640 else nil,
					canAccessTrustedContacts = if FFlagConnectionManagementChips then state else nil,
				}),

				NoResultsView = if flag2 and (not FFlagTrustedFriendCandidatesSection or not v2)
					then React.createElement(EmptyResultsView, { layoutOrder = 6 })
					else nil,

				NoFriendsView = if flag
					then React.createElement(NoFriendsView, {
						layoutOrder = 6,
						pageLoadingTimeReport = pageLoadingTimeReport,
						openAddFriendsPage = openAddFriendsPage,
					})
					else nil,

				UserListLayoutAdaptor = if FFlagFriendsPageUserListEnabled
					then (if not flag2 and not flag then React.createElement(UserListLayoutAdaptor, {
						layoutOrder = 6,
						layoutMode = LayoutMode.Vertical,
						header = { title = localization.peopleYouMayKnow },
						entities = props.friends,
						isScrollEnabled = false,
						renderRow = renderRow,
						ctaConfig = if FFlagFriendsPageUserListCtaEnabled then FriendsLandingCtaConfig else nil,
						configs = configs,
						hasMore = hasMore,
						onLoadMore = callback2,
					}) else nil)
					else nil,

				FriendsGridView = if FFlagFriendsPageUserListEnabled then nil
					elseif not flag2 and not flag then React.createElement(CollectionGrid, {
						containerRef = containerRef,
						LayoutOrder = 6,
						items = props.friends,
						verticalScrollingFrameRef = ref,
						renderItem = renderItem,
						getItemHeight = getItemHeight,
						numColumns = result2.itemsPerRow,
						columnGap = gridHorizontalSpacing,
						verticalPadding = verticalPadding,
						onContainerSizeChanged = onContainerSizeChanged,
					})
					else nil,

				TrustedFriendCandidatesSection = if FFlagTrustedFriendCandidatesSection and v2
					then (if FFlagFriendsDeepLinkScrollToCandidates then React.createElement(
						"Frame",
						{
							Size = UDim2.fromScale(1, 0),
							AutomaticSize = Enum.AutomaticSize.Y,
							BackgroundTransparency = 1,
							LayoutOrder = 7,
							ref = if context.initialSection == pageSections.TrustedFriendCandidates then ref2 else nil,
						},
						{
							Content = React.createElement(TrustedFriendCandidatesHost.TrustedFriendCandidatesHost, {
								layoutOrder = 1,
								refreshSignal = refreshSignal,
							}),
						}
					) else React.createElement(TrustedFriendCandidatesHost.TrustedFriendCandidatesHost, {
						layoutOrder = 7,
						refreshSignal = refreshSignal,
					}))
					else nil,

				showMoreFrame = if FFlagFriendsPageUserListEnabled then nil
					elseif hasMore then React.createElement("Frame", {
						Size = UDim2.new(1, 0, 0, Constants.CTA_BUTTON_HEIGHT),
						BackgroundTransparency = 1,
						LayoutOrder = 7,
					}, {
						UIPadding = React.createElement("UIPadding", {
							PaddingLeft = UDim.new(0, 2),
							PaddingRight = UDim.new(0, 2),
							PaddingTop = UDim.new(0, 10),
						}),
						showMoreButton = React.createElement(Button, {
							buttonType = ButtonType.Secondary,
							size = UDim2.new(1, 0, 1, 0),
							onActivated = callback2,
							text = localization.showMore,
						}),
					})
					else nil,

				additionalPadding = React.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, yOffset),
					BackgroundTransparency = 1,
					LayoutOrder = 8,
				}),
			}),
		}),
	})
end

return FriendsLandingPage