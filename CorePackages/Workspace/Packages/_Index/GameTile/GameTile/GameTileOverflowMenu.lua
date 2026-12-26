local UserInputService = game:GetService("UserInputService")

local GameTile = script:FindFirstAncestor("GameTile")
local parent = GameTile.Parent

local AppBlox = require(parent.AppBlox)
local CentralOverlay = require(parent.CentralOverlay)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local Loggers = require(parent.Loggers)
local React = require(parent.React)
local Responsive = require(parent.Responsive)
local RoactServiceTags = require(parent.RoactServiceTags)
local RoactUtils = require(parent.RoactUtils)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local SharedFlags = require(parent.SharedFlags)
local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local Selectors = require(parent.NavigationRodux).Selectors

local getOverflowMenuSignalStore = AppBlox.getOverflowMenuSignalStore
local OverflowMenu = AppBlox.OverflowMenu
local CloseCentralOverlay = CentralOverlay.Thunks.CloseCentralOverlay
local SetCentralOverlay = CentralOverlay.Actions.SetCentralOverlay
local useTokens = Foundation.Hooks.useTokens
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local AbuseVector = require(parent.GenericAbuseReporting.AbuseVector)
local OpenDynamicAbuseReport = require(parent.GenericAbuseReporting.OpenDynamicAbuseReport)
local useLocalization = Localization.Hooks.useLocalization
local flaggedMutedError = Loggers.flaggedMutedError
local useLastInput = Responsive.useLastInput
local RoactNetworking = RoactServiceTags.RoactNetworking
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local CentralOverlayType = RobloxAppEnums.CentralOverlayType
local useRoactService = RobloxAppHooks.useRoactService
local gameTileOverflowMenuAction = DiscoveryAnalytics.Events.gameTileOverflowMenuAction

local activateGameNotInterested = require(GameTile.activateGameNotInterested)
local useGameTileActions = require(GameTile.useGameTileActions)
local useGameTileOverflowMenuFocusNavigation = require(GameTile.useGameTileOverflowMenuFocusNavigation)
local TileOverflowMenuItems = require(GameTile.GameTileConstants).TileOverflowMenuItems

local FFlagUseNavigationSelectors = SharedFlags.FFlagUseNavigationSelectors
local FFlagSignalsNavP3fGameDetails = SharedFlags.FFlagSignalsNavP3fGameDetails

local useSignalState = require(parent.SignalsReact).useSignalState

local getLegacyNavigationStore =
	if FFlagSignalsNavP3fGameDetails then require(parent.NavigationRodux).GetLegacyNavigationStore else nil

local FFlagLuaAppEnableReportExperience = SharedFlags.FFlagLuaAppEnableReportExperience
local FFlagAddThumbnailSelectorReport = SharedFlags.FFlagAddThumbnailSelectorReport
local FFlagLuaAppContinueSortInstantPlay = SharedFlags.FFlagLuaAppContinueSortInstantPlay
local FFlagLuaAppNotInterestedMobileSnackbar = SharedFlags.FFlagLuaAppNotInterestedMobileSnackbar
local FFlagLuaAppFixExplicitFeedbackConsoleTelemetry = SharedFlags.FFlagLuaAppFixExplicitFeedbackConsoleTelemetry
local FFlagLuaAppEnableNxMRoduxApportioning = SharedFlags.FFlagLuaAppEnableNxMRoduxApportioning
local FFlagLuaAppGameTileNotInterestedDirectAction = SharedFlags.FFlagLuaAppGameTileNotInterestedDirectAction

local function GameTileOverflowMenu(props)
	if FFlagLuaAppGameTileNotInterestedDirectAction then
		local tokens = useTokens()
		local lastInput = useLastInput()
		local menuKey = props.menuKey
		local vector2 = Vector2.new(1, 0)
		local udim = UDim2.new(1, -tokens.Padding.Medium, 0, tokens.Padding.Medium)
		local overflowMenuSignalStore = getOverflowMenuSignalStore()
		local collectionId = props.collectionId or ""
		local keys = {}
		for key, _ in props.availableMenuItems do
			table.insert(keys, key)
		end
		local availableMenuItems = table.concat(keys, ",")

		local onMenuOpenChanged = React.useCallback(function(flag: boolean)
			if props.onMenuOpenChanged then
				props.onMenuOpenChanged(flag, availableMenuItems)
			end
		end, { props.onMenuOpenChanged, availableMenuItems })

		local callback = React.useCallback(
			function(menuItem: string)
				local v = {
					universeId = props.universeId,
					sortId = collectionId,
					actionType = "GameTileOverflowMenuItemActivated",
					menuItem = menuItem,
					availableMenuItems = availableMenuItems,
					contentType = if FFlagLuaAppEnableNxMRoduxApportioning then props.contentType else nil,
				}

				gameTileOverflowMenuAction(v, props.appPage)
			end,
			{
				props.appPage,
				props.universeId,
				collectionId,
				availableMenuItems,
				if FFlagLuaAppEnableNxMRoduxApportioning then props.contentType else nil,
			}
		)

		local setFocusRef
		if not FFlagLuaAppFixExplicitFeedbackConsoleTelemetry then
			setFocusRef = useGameTileOverflowMenuFocusNavigation(menuKey, props.isSelected, props.parentRef)
		end

		local menuItems = useGameTileActions(props, callback)

		if FFlagLuaAppFixExplicitFeedbackConsoleTelemetry then
			setFocusRef = useGameTileOverflowMenuFocusNavigation(
				menuKey,
				props.isSelected,
				props.parentRef,
				onMenuOpenChanged
			)
		end

		local current = if FFlagSignalsNavP3fGameDetails
			then useSignalState(getLegacyNavigationStore(false).getCurrentRouteKey)
			else useSelector(function(p)
				if FFlagUseNavigationSelectors then
					return Selectors.selectCurrentRoactNavigationRoute(p).key or ""
				end
				return p.Navigation.currentRoute.key or ""
			end)

		local ref = React.useRef(current)

		React.useEffect(function()
			if current ~= ref.current then
				overflowMenuSignalStore.closeMenu(menuKey)
			end
		end, { current, menuKey, overflowMenuSignalStore.closeMenu })

		React.useEffect(function()
			local inputBeganConnection
			if props.menuOpen then
				inputBeganConnection = UserInputService.InputBegan:Connect(
					function(input, _: boolean)
						if input.UserInputType == Enum.UserInputType.MouseButton1 and not props.isHovered then
							overflowMenuSignalStore.closeMenu(menuKey)
						end
					end
				)
			end
			return function()
				if inputBeganConnection then
					inputBeganConnection:Disconnect()
				end
			end
		end, { props.menuOpen, props.isHovered, menuKey, overflowMenuSignalStore.closeMenu })

		return React.createElement(OverflowMenu, {
			anchorPoint = vector2,
			anchorPosition = udim,
			menuItems = menuItems,
			hasOverflowButton = lastInput == Responsive.Input.Pointer,
			shouldShowAnchor = props.isHovered,
			buttonIconBackgroundStyle = tokens.Color.OverMedia.OverMedia_0,
			menuKey = menuKey,
			setFocusRef = setFocusRef,
			onMenuOpenChanged = onMenuOpenChanged,
			buttonIconSize = IconSize.Small,
		})
	end

	local dispatch = useDispatch()
	local tokens = useTokens()
	local lastInput = useLastInput()
	local networking = useRoactService(RoactNetworking)
	local localizedStrings = useLocalization({
		notInterested = "Feature.GameDetails.Action.NotInterested",
		whyThisAd = "Feature.GameDetails.Action.WhyThisAd",
		reportAd = "Feature.GameDetails.Action.ReportAd",
		gameDetails = FFlagLuaAppContinueSortInstantPlay and "Feature.GameDetails.Action.GameDetails" or nil,
		reportExperience = FFlagLuaAppEnableReportExperience and "Feature.GameDetails.Action.Report" or nil,
		dialogTitle = "Feature.GameDetails.Label.ProvideFeedbackTitle",
		dialogText = "Feature.GameDetails.Message.HelpImproveExperience",
		checkboxListTitle = "Feature.GameDetails.Message.HidingExperienceQuestion",
		tooRepetitive = "Feature.GameDetails.Label.TooRepetitive",
		dontLikeGame = "Feature.GameDetails.Label.DontLikeGame",
		dontLikeImage = "Feature.GameDetails.Label.DontLikeImage",
		inappropriateContent = "Feature.GameDetails.Label.InappropriateContent",
		somethingElse = "Feature.GameDetails.Label.SomethingElse",
		suggestLessOften = FFlagLuaAppNotInterestedMobileSnackbar and "Feature.GameDetails.Message.SuggestLessOften"
			or nil,
	})

	local collectionId = props.collectionId or ""
	local menuKey = props.menuKey
	local vector2 = Vector2.new(1, 0)
	local udim = UDim2.new(1, -tokens.Padding.Medium, 0, tokens.Padding.Medium)
	local overflowMenuSignalStore = getOverflowMenuSignalStore()

	local setFocusRef
	if not FFlagLuaAppFixExplicitFeedbackConsoleTelemetry then
		setFocusRef = useGameTileOverflowMenuFocusNavigation(menuKey, props.isSelected, props.parentRef)
	end

	local keys = {}
	for key, _ in props.availableMenuItems do
		table.insert(keys, key)
	end
	local availableMenuItems = table.concat(keys, ",")

	local onMenuOpenChanged = React.useCallback(function(flag: boolean)
		if props.onMenuOpenChanged then
			props.onMenuOpenChanged(flag, availableMenuItems)
		end
	end, { props.onMenuOpenChanged, availableMenuItems })

	local callback = React.useCallback(
		function(menuItem: string)
			local v = {
				universeId = props.universeId,
				sortId = collectionId,
				actionType = "GameTileOverflowMenuItemActivated",
				menuItem = menuItem,
				availableMenuItems = availableMenuItems,
				contentType = if FFlagLuaAppEnableNxMRoduxApportioning then props.contentType else nil,
			}

			gameTileOverflowMenuAction(v, props.appPage)
		end,
		{
			props.appPage,
			props.universeId,
			collectionId,
			availableMenuItems,
			if FFlagLuaAppEnableNxMRoduxApportioning then props.contentType else nil,
		}
	)

	if FFlagLuaAppFixExplicitFeedbackConsoleTelemetry then
		setFocusRef = useGameTileOverflowMenuFocusNavigation(
			menuKey,
			props.isSelected,
			props.parentRef,
			onMenuOpenChanged
		)
	end

	local onActivated = if FFlagLuaAppContinueSortInstantPlay
		then React.useCallback(function()
			if props.onGameDetailsActivated then
				props.onGameDetailsActivated()
			end

			callback(TileOverflowMenuItems.GameDetails)
		end, { props.onGameDetailsActivated, callback })
		else nil

	local onActivated2 = React.useCallback(
		function()
			local result = activateGameNotInterested({
				appPage = props.appPage,
				collectionId = collectionId,
				dispatch = dispatch,
				isSponsored = props.isSponsored,
				localizedStrings = localizedStrings,
				networking = networking,
				placeId = props.placeId,
				setGameHidden = props.setGameHidden,
				universeId = props.universeId,
			})

			if result then
				callback(TileOverflowMenuItems.NotInterested)
			end
		end,
		{
			collectionId,
			dispatch,
			localizedStrings,
			networking,
			callback,
			props.appPage,
			props.isSponsored,
			props.placeId,
			props.setGameHidden,
			props.universeId,
		}
	)

	local onActivated3 = React.useCallback(
		function()
			dispatch(SetCentralOverlay(CentralOverlayType.WhyThisAdModal, {
				universeId = props.universeId,
				payerName = props.payerName,
				sponsoredUserCohort = props.sponsoredUserCohort,
				contentType = if FFlagLuaAppEnableNxMRoduxApportioning then props.contentType else nil,
			}))

			callback(TileOverflowMenuItems.WhyThisAd)
		end,
		{
			dispatch,
			props.universeId,
			props.payerName,
			props.sponsoredUserCohort,
			if FFlagLuaAppEnableNxMRoduxApportioning then props.contentType else nil,
			callback,
		}
	)

	local onActivated4 = React.useCallback(
		function()
			if not props.adId then
				flaggedMutedError("ReportSponsoredAdError", "Report ad clicked without valid target ad id")
				return
			end

			dispatch(OpenDynamicAbuseReport({
				abuseVector = AbuseVector.AdV2,
				targetId = props.adId,
				onClose = function()
					dispatch(CloseCentralOverlay())
				end,
			}))

			callback(TileOverflowMenuItems.ReportAd)
		end,
		{
			dispatch,
			props.adId,
			callback,
		}
	)

	local onActivated5 = if FFlagLuaAppEnableReportExperience
		then React.useCallback(
			function()
				if not props.placeId then
					flaggedMutedError(
						"ReportExperienceError",
						"Report experience clicked without valid target place id"
					)
					return
				end

				dispatch(OpenDynamicAbuseReport({
					abuseVector = AbuseVector.GameTile,
					targetId = props.placeId,
					custom = if FFlagAddThumbnailSelectorReport then {
						universeId = props.universeId,
					} else nil,

					onClose = function()
						dispatch(CloseCentralOverlay())
					end,
				}))

				callback(TileOverflowMenuItems.ReportExperience)
			end,
			{
				dispatch,
				props.placeId,
				props.universeId,
				callback,
			}
		)
		else nil

	local menuItems = React.useMemo(
		function()
			local list = {}

			if FFlagLuaAppContinueSortInstantPlay and props.availableMenuItems[TileOverflowMenuItems.GameDetails] then
				table.insert(list, {
					icon = "icons/actions/info",
					id = TileOverflowMenuItems.GameDetails,
					text = localizedStrings.gameDetails,
					onActivated = onActivated,
				})
			end

			if props.availableMenuItems[TileOverflowMenuItems.NotInterested] then
				table.insert(list, {
					icon = "icons/actions/block",
					id = TileOverflowMenuItems.NotInterested,
					text = localizedStrings.notInterested,
					onActivated = onActivated2,
				})
			end

			if props.availableMenuItems[TileOverflowMenuItems.WhyThisAd] then
				table.insert(list, {
					icon = "icons/actions/info",
					id = TileOverflowMenuItems.WhyThisAd,
					text = localizedStrings.whyThisAd,
					onActivated = onActivated3,
				})
			end

			if props.availableMenuItems[TileOverflowMenuItems.ReportAd] then
				table.insert(list, {
					icon = IconName.Flag,
					id = TileOverflowMenuItems.ReportAd,
					text = localizedStrings.reportAd,
					onActivated = onActivated4,
				})
			end

			if
				FFlagLuaAppEnableReportExperience
				and props.availableMenuItems[TileOverflowMenuItems.ReportExperience]
			then
				table.insert(list, {
					icon = IconName.Flag,
					id = TileOverflowMenuItems.ReportExperience,
					text = localizedStrings.reportExperience,
					onActivated = onActivated5,
				})
			end

			return list
		end,
		{
			if FFlagLuaAppContinueSortInstantPlay then onActivated else nil,
			onActivated2,
			localizedStrings,
			onActivated3,
			FFlagLuaAppEnableReportExperience and onActivated4 or nil,
			FFlagLuaAppEnableReportExperience and onActivated5 or nil,
			props.isSponsored,
			props.availableMenuItems,
		}
	)

	local current = if FFlagSignalsNavP3fGameDetails
		then useSignalState(getLegacyNavigationStore(false).getCurrentRouteKey)
		else useSelector(function(p)
			if FFlagUseNavigationSelectors then
				return Selectors.selectCurrentRoactNavigationRoute(p).key or ""
			end
			return p.Navigation.currentRoute.key or ""
		end)

	local ref = React.useRef(current)

	React.useEffect(function()
		if current ~= ref.current then
			overflowMenuSignalStore.closeMenu(menuKey)
		end
	end, { current, menuKey })

	React.useEffect(function()
		local inputBeganConnection
		if props.menuOpen then
			inputBeganConnection = UserInputService.InputBegan:Connect(function(input, _: boolean)
				if input.UserInputType == Enum.UserInputType.MouseButton1 and not props.isHovered then
					overflowMenuSignalStore.closeMenu(menuKey)
				end
			end)
		end
		return function()
			if inputBeganConnection then
				inputBeganConnection:Disconnect()
			end
		end
	end, { props.menuOpen, props.isHovered, menuKey })

	return React.createElement(OverflowMenu, {
		anchorPoint = vector2,
		anchorPosition = udim,
		menuItems = menuItems,
		hasOverflowButton = lastInput == Responsive.Input.Pointer,
		shouldShowAnchor = props.isHovered,
		buttonIconBackgroundStyle = tokens.Color.OverMedia.OverMedia_0,
		menuKey = menuKey,
		setFocusRef = setFocusRef,
		onMenuOpenChanged = onMenuOpenChanged,
		buttonIconSize = IconSize.Small,
	})
end

return React.memo(GameTileOverflowMenu)