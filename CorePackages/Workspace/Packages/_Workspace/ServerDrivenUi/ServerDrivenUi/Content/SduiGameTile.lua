local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local React = require(parent.React)
local Responsive = require(parent.Responsive)
local GetInputModeStore = Responsive.GetInputModeStore
local AppBlox = require(parent.AppBlox)
local Foundation = require(parent.Foundation)
local Cryo = require(parent.Cryo)
local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local localizeStrings = require(parent.Localization).localizeStrings
local useTokens = Foundation.Hooks.useTokens
local usePreferences = Foundation.Hooks.usePreferences
local gameTileOverflowMenuAction = DiscoveryAnalytics.Events.gameTileOverflowMenuAction

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiActionType = SduiCoreSystem.SduiActionType
local SduiBuilder = SduiCoreSystem.SduiBuilder
local SduiErrors = SduiCoreSystem.SduiErrors
local getSduiComponentWrapper = SduiCoreSystem.getSduiComponentWrapper
local SduiSharedContent = require(parent.SduiSharedContent)
local SduiPlayButton = SduiSharedContent.SduiPlayButton
local SduiTileOverflowMenu = SduiSharedContent.SduiTileOverflowMenu
local SduiParsers = SduiCoreSystem.SduiParsers
local SduiParseHelpers = SduiCoreSystem.SduiParseHelpers
local useUidRefString = SduiCoreSystem.useUidRefString
local findAnalyticsFieldInAncestors = SduiCoreSystem.findAnalyticsFieldInAncestors
local VideoUtils = require(parent.VideoUtils)
local VideoEndReason = VideoUtils.AnalyticsEnums.VideoEndReason

local GameTile = require(parent.GameTile)
local default = GameTile.HoverTileCoordinator.default
local ZoomAnimatedFrame = GameTile.ZoomAnimatedFrame
local getGameTileHiddenStore = GameTile.getGameTileHiddenStore
local useTriggerGameTileFeedbackCallbacks = require(parent.GameCollections).useTriggerGameTileFeedbackCallbacks
local getOverflowMenuSignalStore = AppBlox.getOverflowMenuSignalStore
local SduiTile = require(ServerDrivenUi.Content.SduiTile)
local SduiGameVideoThumbnail = require(ServerDrivenUi.Content.SduiGameVideoThumbnail)
local TileHoverShadow = require(ServerDrivenUi.Content.TileHoverShadow)
local SduiGameTileFooter = require(ServerDrivenUi.Content.SduiGameTileFooter)
local SduiHoldToPlay = require(ServerDrivenUi.FocusNavigation.SduiHoldToPlay)
local SduiDefaultTileImage = require(ServerDrivenUi.Content.SduiDefaultTileImage)

local FFlagSduiTileDisableLegacyHover = require(ServerDrivenUi.Flags).FFlagSduiTileDisableLegacyHover
local FFlagEnableGameJoinEarlyAccess = require(parent.SharedFlags).FFlagEnableGameJoinEarlyAccess
local FFlagLuaAppSduiGameTileFeedback = require(parent.SharedFlags).FFlagLuaAppSduiGameTileFeedback

local FFlagLuaAppSduiGameTileInteractionFeedback = require(parent.SharedFlags).FFlagLuaAppSduiGameTileInteractionFeedback
local FFlagSduiFixSearchTelemetry = require(parent.SharedFlags).FFlagSduiFixSearchTelemetry

local defineFastFlag = game:DefineFastFlag("SduiGameTileDisableDefaultPlayButtonOnHover", false)
local FFlagSduiGameTileEnableHoverInVR = require(parent.SharedFlags).FFlagSduiGameTileEnableHoverInVR
local FFlagSduiGameTileDirectAction = require(parent.SharedFlags).FFlagSduiGameTileDirectAction

local FFlagLuaAppNotInterestedTileFeedbackButton = require(parent.SharedFlags).FFlagLuaAppNotInterestedTileFeedbackButton

local FFlagSduiGameTileUseFooterComponentAsDefault = require(parent.SharedFlags).FFlagSduiGameTileUseFooterComponentAsDefault

local FFlagLuaAppSduiGameTileFooterTrailingComponent = require(parent.SharedFlags).FFlagLuaAppSduiGameTileFooterTrailingComponent
local FFlagSduiActiveFriendsFooterTreatment = require(parent.SharedFlags).FFlagSduiActiveFriendsFooterTreatment
local FFlagLuaAppSduiGameTileLaunchData = require(parent.SharedFlags).FFlagLuaAppSduiGameTileLaunchData

local FFlagLuaAppSduiTileHoverAndFocusThumbnailOverlay = require(parent.SharedFlags).FFlagLuaAppSduiTileHoverAndFocusThumbnailOverlay

local signal
if FFlagLuaAppSduiGameTileFeedback then
	signal = Signals.createSignal(false)
end

local function SduiGameTile(props)
	local tokens = useTokens()
	local preferences = usePreferences()
	local enableLegacyHoverState = not FFlagSduiTileDisableLegacyHover and props.enableLegacyHoverState
	local videoPlaybackContext = props.sduiContext.videoPlaybackContext

	local ref = React.useRef(nil)

	local uidRefString = useUidRefString()
	local current = uidRefString.current

	local universeId = props.universeId
	local placeId = props.placeId
	local placeIdOverride
	local experienceJoinData
	local result
	if FFlagLuaAppSduiGameTileLaunchData then
		placeIdOverride = if props.placeIdOverride ~= "" then props.placeIdOverride else nil
		local launchDataOverride = if props.launchDataOverride ~= "" then props.launchDataOverride else nil
		experienceJoinData = React.useMemo(function()
			return if launchDataOverride then { launchData = launchDataOverride } else nil
		end, { launchDataOverride })
		result = React.useMemo(function()
			if not placeIdOverride and not experienceJoinData then
				return nil
			end
			return {
				placeId = placeId,
				universeId = universeId,
				placeIdOverride = placeIdOverride,
				experienceJoinData = experienceJoinData,
			}
		end, { placeId, universeId, placeIdOverride, experienceJoinData })
	end

	local ref2 = React.useRef(nil)
	local setGuiObject = React.useCallback(function(p)
		ref2.current = p
		if props.setGuiObject then
			props.setGuiObject(p)
		end
	end, { props.setGuiObject })

	local hasHiddenStateComponent
	local signalState
	local signalState2
	local triggerFeedback
	if FFlagLuaAppSduiGameTileFeedback then
		hasHiddenStateComponent = props.overflowMenuComponent ~= nil
			and props.collectionId ~= nil
			and props.collectionId ~= ""
			and props.hiddenStateComponent ~= nil

		local result2 = React.useMemo(function()
			if not hasHiddenStateComponent then
				return signal
			end

			local getHiddenGames = getGameTileHiddenStore(props.collectionId).getHiddenGames
			return Signals.createComputed(function(p)
				return getHiddenGames(p)[universeId] == true
			end)
		end, { hasHiddenStateComponent, props.collectionId, universeId })

		signalState = SignalsReact.useSignalState(result2)

		if FFlagLuaAppNotInterestedTileFeedbackButton then
			local result3 = React.useMemo(function()
				if not hasHiddenStateComponent then
					return signal
				end

				local getFeedbackOpeners = getGameTileHiddenStore(props.collectionId).getFeedbackOpeners
				return Signals.createComputed(function(p)
					return getFeedbackOpeners(p)[tostring(universeId)] ~= nil
				end)
			end, { hasHiddenStateComponent, props.collectionId, universeId })

			signalState2 = SignalsReact.useSignalState(result3)
		end

		triggerFeedback = props.sduiContext.dependencies.triggerFeedback
	end

	local ref3 = React.useRef(false)
	local setDisabledForHold = React.useCallback(function(current: boolean)
		ref3.current = current
	end, {})
	local triggerGameTileFeedbackCallbacks, fn
	if FFlagLuaAppSduiGameTileInteractionFeedback then
		triggerGameTileFeedbackCallbacks, fn = useTriggerGameTileFeedbackCallbacks(triggerFeedback)
	end
	local onActivated = React.useCallback(
		function()
			props.sduiContext.dependencies.logger.reportCounter(
				SduiErrors.SduiCounterName.GameTileActivated,
				{
					name = GetInputModeStore(false).getLastInputType(false),
				},
				true
			)

			local function logFailure(p)
				local stringifyValue = if p then SduiParseHelpers.stringifyValue(p) else ""
				local stringifyValue2 = SduiParseHelpers.stringifyValue(props.componentConfig)
				props.sduiContext.dependencies.logger.reportError(SduiErrors.SduiErrorType.FailedToExecuteAction, {
					componentType = "GameTile",
					message = `Error executing GameTile.onActivated error: '{stringifyValue}' config: {stringifyValue2}`,
					name = GetInputModeStore(false).getLastInputType(false),
				}, props.sduiContext.appPage)
			end

			local success, result2 = pcall(function()
				if ref3.current then
					props.sduiContext.dependencies.logger.reportCounter(
						SduiErrors.SduiCounterName.GameTileActivatedWhenDisabled,
						{
							name = GetInputModeStore(false).getLastInputType(false),
						}
					)
				else
					if videoPlaybackContext then
						videoPlaybackContext.videoPlaybackCoordinator:reset(
							VideoEndReason.TileClicked,
							nil,
							universeId,
							nil
						)
					end

					if props.onActivated then
						props.onActivated()
					else
						local safeParseCallback = SduiParsers.safeParseCallback({
							actionType = SduiActionType.OpenGameDetails,
							actionParams = if FFlagLuaAppSduiGameTileLaunchData and result
								then result
								else {
									placeId = placeId,
									universeId = universeId,
								},
						}, props.sduiContext, props.analyticsContext)
						if safeParseCallback then
							props.sduiContext.dependencies.logger.reportCounter(
								SduiErrors.SduiCounterName.GameTileActivatedExecuteCallback,
								{
									name = GetInputModeStore(false).getLastInputType(false),
								},
								true
							)
							safeParseCallback()
						else
							logFailure("Callback is nil after parsing")
						end
					end
				end
			end)
			if not success then
				logFailure(result2)
			end

			if FFlagLuaAppSduiGameTileInteractionFeedback and fn then
				fn()
			end
		end,
		{
			props.onActivated,
			props.sduiContext,
			props.analyticsContext,
			placeId,
			universeId,
			props.componentConfig,
			videoPlaybackContext,
			if FFlagLuaAppSduiGameTileInteractionFeedback then fn else nil,
			if FFlagLuaAppSduiGameTileLaunchData then result else nil,
		}
	)

	local isSelected, setIsSelected = React.useState(false)
	local isHovered, setIsHovered = React.useState(false)

	local onSelectionGained = React.useCallback(function()
		setIsSelected(true)
		if props.setCustomConditionState then
			props.setCustomConditionState("selected", true)
		end
	end, { props.setCustomConditionState })

	local onSelectionLost = React.useCallback(function()
		setIsSelected(false)
		if props.setCustomConditionState then
			props.setCustomConditionState("selected", false)
		end
	end, { props.setCustomConditionState })

	if FFlagLuaAppSduiGameTileFeedback then
		React.useEffect(function()
			if signalState then
				getOverflowMenuSignalStore().closeMenu(current)
				onSelectionLost()
			end
		end, { signalState, current, onSelectionLost })
	end

	local ref4 = React.useRef(0)

	if isHovered == false then
		ref4.current = 0
	end

	local default2 = default.default
	local onMouseEnter = React.useCallback(function()
		if
			ref4.current == 0
			and current
			and (if FFlagSduiGameTileEnableHoverInVR then GetInputModeStore(false).getPreferredInputType(false) == Responsive.Input.Pointer else GetInputModeStore(false).getLastInputType(false) == Responsive.Input.Pointer)
		then
			default2:requestHover(current)
		end

		ref4.current += 1
	end, { current })
	local onMouseLeave = React.useCallback(function()
		ref4.current -= 1
		if ref4.current < 0 then
			ref4.current = 0
		end
		if ref4.current == 0 and current then
			default2:cancelHover(current)
		end
	end, { current })

	React.useEffect(function()
		local current2 = current
		local v = isHovered

		local changedConnection = default2.changed:connect(function(p)
			local flag = p == current
			setIsHovered(flag)

			if props.setCustomConditionState and flag ~= v then
				props.setCustomConditionState("hovered", flag)
			end
			v = flag
		end)
		return function()
			default2:cancelHover(current2)
			ref4.current = 0

			if changedConnection ~= nil then
				changedConnection:disconnect()
			end
		end
	end, { current, props.setCustomConditionState })

	local onMenuOpenChanged
	local callback
	if FFlagLuaAppSduiGameTileFeedback then
		onMenuOpenChanged = React.useCallback(function(flag: boolean)
			gameTileOverflowMenuAction({
				universeId = universeId,
				sortId = props.collectionId,
				actionType = flag and "GameTileOverflowMenuClosed" or "GameTileOverflowMenuOpened",
			}, props.sduiContext.appPage)
		end, { universeId, props.collectionId, props.sduiContext.appPage })

		callback = React.useCallback(
			function()
				local overflowMenuSignalStore = getOverflowMenuSignalStore()
				if triggerFeedback and not overflowMenuSignalStore.getIsMenuOpen(current) then
					triggerFeedback("TileLongPress", "Press", props.sduiContext.appPage or "Unknown", {
						universeId = universeId,
						sortId = props.collectionId,
					})
				end

				overflowMenuSignalStore.openMenu(current)
				onMenuOpenChanged(false)
			end,
			{
				triggerFeedback,
				current,
				props.sduiContext.appPage,
				props.collectionId,
				onMenuOpenChanged,
				universeId,
			}
		)
	end

	local onActivatedEffect = React.useCallback(function()
		if isHovered then
			default2:reset()
		end
	end, { isHovered })

	local ctaButtonComponent = React.useMemo(
		function()
			if props.ctaButtonComponent then
				return props.ctaButtonComponent
			end

			if not isHovered or defineFastFlag and props.disableDefaultPlayButtonOnHover then
				return nil
			end

			local analyticsContext = SduiBuilder.buildAnalyticsContext({}, props.analyticsContext, {
				universeId = universeId,
				placeId = placeId,
				eventContext = if FFlagSduiFixSearchTelemetry
					then findAnalyticsFieldInAncestors("eventContext", props.analyticsContext, "ExperienceTile")
					else "ExperienceTile",

				referralSource = props.sduiContext.appPage,
			})

			if not FFlagSduiTileDisableLegacyHover and props.enableLegacyHoverState then
				return React.createElement(SduiPlayButton, {
					universeId = universeId,
					placeId = if FFlagLuaAppSduiGameTileLaunchData and placeIdOverride then placeIdOverride else placeId,

					rootPlaceId = if FFlagLuaAppSduiGameTileLaunchData and placeIdOverride then placeId else nil,
					experienceJoinData = if FFlagLuaAppSduiGameTileLaunchData then experienceJoinData else nil,
					openGameDetailsActionParams = if FFlagLuaAppSduiGameTileLaunchData then result else nil,
					buttonSize = "Medium",
					fillBehavior = "Fill",
					isPlayableWhenLoading = true,
					preferSecondaryPlayButton = true,

					sduiContext = props.sduiContext,
					analyticsContext = analyticsContext,
					enableEarlyAccessState = if FFlagEnableGameJoinEarlyAccess then false else nil,
					onActivatedEffect = onActivatedEffect,
					enableUiBloxButton = props.enableUiBloxButton == nil or props.enableUiBloxButton,
					openGameDetailsOnPurchaseRequired = props.openGameDetailsOnPurchaseRequired == nil
						or props.openGameDetailsOnPurchaseRequired,
				})
			end

			local localization = props.sduiContext.dependencies.localization
			local localizeStrings2 = localizeStrings(localization, { Join = "Common.VisitGame.Label.Play" })

			return React.createElement(SduiPlayButton, {
				universeId = universeId,
				placeId = if FFlagLuaAppSduiGameTileLaunchData and placeIdOverride then placeIdOverride else placeId,

				rootPlaceId = if FFlagLuaAppSduiGameTileLaunchData and placeIdOverride then placeId else nil,
				experienceJoinData = if FFlagLuaAppSduiGameTileLaunchData then experienceJoinData else nil,
				openGameDetailsActionParams = if FFlagLuaAppSduiGameTileLaunchData then result else nil,

				sduiContext = props.sduiContext,
				playableText = localizeStrings2.Join,
				hidePlayableIcon = true,
				height = 40,
				width = UDim.new(0, 60),
				buttonSize = "Medium",
				analyticsContext = analyticsContext,
				hideOptionalText = true,
				isPlayableWhenLoading = true,
				preferSecondaryPlayButton = true,
				enableEarlyAccessState = if FFlagEnableGameJoinEarlyAccess then false else nil,
				onActivatedEffect = onActivatedEffect,
				enableUiBloxButton = props.enableUiBloxButton == nil or props.enableUiBloxButton,
				openGameDetailsOnPurchaseRequired = props.openGameDetailsOnPurchaseRequired == nil
					or props.openGameDetailsOnPurchaseRequired,
			})
		end,
		{
			isHovered,
			props.enableLegacyHoverState,
			universeId,
			placeId,
			props.ctaButtonComponent,
			props.analyticsContext,
			props.sduiContext,
			onActivatedEffect,
			props.enableUiBloxButton,
			props.openGameDetailsOnPurchaseRequired,
			if defineFastFlag then props.disableDefaultPlayButtonOnHover else nil,
			if FFlagLuaAppSduiGameTileLaunchData then placeIdOverride else nil,
			if FFlagLuaAppSduiGameTileLaunchData then experienceJoinData else nil,
			if FFlagLuaAppSduiGameTileLaunchData then result else nil,
		}
	)

	local v = if FFlagSduiTileDisableLegacyHover
		then nil
		else React.useCallback(
			function(offset: number, backgroundColor: Color3, offset2: number)
				if props.enableLegacyHoverState then
					return React.createElement("Frame", {
						AutomaticSize = Enum.AutomaticSize.Y,
						Position = UDim2.new(0, -offset, 0, -offset),
						Size = UDim2.new(1, offset * 2, 0, 0),
						BackgroundColor3 = backgroundColor,
						BorderSizePixel = 0,
						BackgroundTransparency = 0,
						[React.Event.MouseEnter] = onMouseEnter,
						[React.Event.MouseLeave] = onMouseLeave,
						ref = ref,
					}, {
						UIListLayout = React.createElement("UIListLayout", {
							FillDirection = Enum.FillDirection.Horizontal,
							HorizontalFlex = Enum.UIFlexAlignment.Fill,
						}),
						UIPadding = React.createElement("UIPadding", {
							PaddingLeft = UDim.new(0, offset),
							PaddingRight = UDim.new(0, offset),
							PaddingBottom = UDim.new(0, offset),
							PaddingTop = UDim.new(0, offset * 2),
						}),
						UICorner = React.createElement("UICorner", {
							CornerRadius = UDim.new(0, offset2),
						}),
						ctaButtonComponent = ctaButtonComponent,
					})
				end
				return nil
			end,
			{ ctaButtonComponent, onMouseEnter, onMouseLeave, props.enableLegacyHoverState }
		)

	local focusNavActionsComponent
	if isSelected then
		if props.focusNavActionsComponent then
			focusNavActionsComponent = React.cloneElement(props.focusNavActionsComponent, {
				extraLocalProps = { guiObject = ref2.current },
			})
		elseif not props.disableHoldToPlay then
			local analyticsContext = SduiBuilder.buildAnalyticsContext({}, props.analyticsContext, {
				eventContext = DiscoveryAnalytics.Constants.Context.HoldToPlayLauncher,
				referralSource = props.sduiContext.appPage,
			})

			focusNavActionsComponent = React.createElement(SduiHoldToPlay, {
				sduiContext = props.sduiContext,
				analyticsContext = analyticsContext,
				universeId = universeId,
				placeId = props.placeId,
				placeIdOverride = if FFlagLuaAppSduiGameTileLaunchData then placeIdOverride else nil,
				experienceJoinData = if FFlagLuaAppSduiGameTileLaunchData then experienceJoinData else nil,
				guiObject = ref2.current,
				setDisabledForHold = setDisabledForHold,
			})
		end
	end

	local _1_Footer = React.useMemo(
		function()
			if props.disableDefaultFooterLogic then
				return props.footerComponent
			end
			return React.createElement(SduiGameTileFooter, {
				isHovered = isHovered,
				isSelected = isSelected,
				ageRatingText = props.ageRatingText,
				footerComponent = props.footerComponent,
				useFooterComponentAsDefault =
					if FFlagSduiGameTileUseFooterComponentAsDefault then props.useFooterComponentAsDefault else nil,

				sduiContext = props.sduiContext,
				universeId = universeId,
				placeId = placeId,
				analyticsContext = props.analyticsContext,
				ratingText = props.ratingText,
				playerCount = props.playerCount,
				metadataFontStyle = props.metadataFontStyle,
				activeFriendsFooterComponent =
					if FFlagSduiActiveFriendsFooterTreatment then props.activeFriendsFooterComponent else nil,
			})
		end,
		{
			isHovered,
			isSelected,
			universeId,
			placeId,
			props.ageRatingText,
			props.disableDefaultFooterLogic,
			props.footerComponent,
			if FFlagSduiGameTileUseFooterComponentAsDefault then props.useFooterComponentAsDefault else nil,
			props.sduiContext,
			props.analyticsContext,
			props.ratingText,
			props.playerCount,
			props.metadataFontStyle,
			if FFlagSduiActiveFriendsFooterTreatment then props.activeFriendsFooterComponent else nil,
		}
	)

	local result2
	if FFlagLuaAppSduiGameTileFooterTrailingComponent then
		result2 = React.useMemo(function()
			if not props.footerTrailingComponent then
				return _1_Footer
			end

			return React.createElement("Frame", {
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 0),
			}, {
				UIListLayout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.Name,
					HorizontalFlex = Enum.UIFlexAlignment.Fill,
				}),
				["1_Footer"] = _1_Footer,
				["2_FooterTrailing"] = props.footerTrailingComponent,
			})
		end, { props.footerTrailingComponent, _1_Footer })
	end

	local element
	if
		FFlagLuaAppSduiGameTileFeedback
		and hasHiddenStateComponent
		and props.overflowMenuComponent
		and not signalState
	then
		element = React.createElement(SduiTileOverflowMenu, {
			componentConfig = props.overflowMenuComponent,
			debugName = "SduiGameTile.OverflowMenu",
			directActionComponentConfig = if FFlagSduiGameTileDirectAction then props.directActionComponent else nil,
			isHovered = isHovered,
			isSelected = isSelected,
			menuKey = current,
			onMenuOpenChanged = onMenuOpenChanged,
			parentRef = ref2,
			sduiContext = props.sduiContext,
			zIndex = 5,
		})
	end

	local imageComponent
	if props.videoPlayer and (not FFlagLuaAppSduiGameTileFeedback or not signalState) then
		local cornerRadius = props.cornerRadius or tokens.Radius.Medium

		local imageComponent2 = props.imageComponent
		if not props.imageComponent and props.image ~= nil then
			imageComponent2 = React.createElement(SduiDefaultTileImage, {
				image = props.image,
				thumbnailBackgroundStyle = props.thumbnailBackgroundStyle,
				isContained = props.isContained,
				cardCornerRadius = cornerRadius,
			})
		end

		imageComponent = React.createElement(SduiGameVideoThumbnail, {
			sduiContext = props.sduiContext,
			analyticsContext = props.analyticsContext,
			videoPlayer = props.videoPlayer,
			imageComponent = imageComponent2,
			universeId = universeId,
			placeId = placeId,
			cornerRadius = cornerRadius,
			isHovered = isHovered,
			isSelected = isSelected,
			playbackCandidateRef = ref2,
		})
	end

	local tile

	if FFlagLuaAppSduiGameTileFeedback and signalState and props.hiddenStateComponent then
		local imageComponent2 = React.createElement(getSduiComponentWrapper(props.hiddenStateComponent), {
			componentConfig = props.hiddenStateComponent,
			debugName = "SduiGameTile.HiddenState",
			extraLocalProps = {
				parentRef = ref2,
				canGiveFeedback = if FFlagLuaAppNotInterestedTileFeedbackButton then signalState2 else nil,
			},
			sduiContext = props.sduiContext,
		})

		tile = React.createElement(SduiTile, {
			anchorPoint = props.anchorPoint,
			automaticSize = props.automaticSize,
			backgroundColor3 = props.backgroundColor3,
			backgroundStyle = props.backgroundStyle,
			containmentPadding = props.containmentPadding,
			cornerRadius = props.cornerRadius,
			imageAspectRatio = props.imageAspectRatio,
			imageComponent = imageComponent2,
			isContained = props.isContained,
			isDisabled = true,
			isHovered = false,
			layoutOrder = props.layoutOrder,
			onMouseEnter = onMouseEnter,
			onMouseLeave = onMouseLeave,
			position = props.position,
			sduiContext = props.sduiContext,
			selectable = false,
			selectionOrder = props.selectionOrder,
			setGuiObject = setGuiObject,
			size = props.size,
			testId = "--sdui-game-tile",
			zIndex = props.zIndex,
		})
	else
		tile = React.createElement(
			SduiTile,
			Cryo.Dictionary.join(props, {
				ctaButtonComponent = ctaButtonComponent,
				onMouseEnter = onMouseEnter,
				onMouseLeave = onMouseLeave,
				onSelectionGained = onSelectionGained,
				onSelectionLost = onSelectionLost,
				onGuiStateChanged =
					if FFlagLuaAppSduiGameTileInteractionFeedback then triggerGameTileFeedbackCallbacks else nil,

				renderLegacyHoverState = if FFlagSduiTileDisableLegacyHover then nil else v,
				isHovered = isHovered,
				isSelected = if FFlagLuaAppSduiTileHoverAndFocusThumbnailOverlay then isSelected else nil,
				imageComponent = imageComponent or props.imageComponent,
				setGuiObject = setGuiObject,
				onActivated = onActivated,
				onTouchLongPress = if FFlagLuaAppSduiGameTileFeedback and element then callback else nil,

				thumbnailOverflowMenuComponent = if FFlagLuaAppSduiGameTileFeedback then element else nil,
				focusNavActionsComponent = focusNavActionsComponent,
				footerComponent = if FFlagLuaAppSduiGameTileFooterTrailingComponent then result2 else _1_Footer,
				testId = "--sdui-game-tile",
			})
		)
	end

	if enableLegacyHoverState then
		local xSmall = tokens.Gap.XSmall
		return React.createElement(ZoomAnimatedFrame, {
			isZoomEnabled = isHovered and (not FFlagLuaAppSduiGameTileFeedback or not signalState),
			expansionOffsetX = xSmall * 2,
			expansionOffsetTop = xSmall,
			expansionOffsetBottom = xSmall,
			reducedMotion = preferences.reducedMotion,
		}, {
			HoverShadow = if isHovered and (not FFlagLuaAppSduiGameTileFeedback or not signalState) and ref
				then React.createElement(TileHoverShadow, {
					contentRef = ref,
					hoverPadding = props.containmentPadding,
					containmentPadding = props.containmentPadding,
				})
				else nil,

			Tile = tile,
		})
	end

	return tile
end

return React.memo(SduiGameTile)