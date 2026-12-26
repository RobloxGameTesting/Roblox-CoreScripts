local AbuseReportMenu = script:FindFirstAncestor("AbuseReportMenu")
local CorePackages = game:GetService("CorePackages")

local GuiService = game:GetService("GuiService")
local IXPService = game:GetService("IXPService")
local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local SafetyService = game:GetService("SafetyService")
local Foundation = require(CorePackages.Packages.Foundation)
local React = require(CorePackages.Packages.React)
local CoreScriptsRootProvider = require(CorePackages.Workspace.Packages.CoreScriptsRoactCommon).CoreScriptsRootProvider

local ReportTypeSelector = require(AbuseReportMenu.Components.ReportTypeSelector)
local Constants = require(AbuseReportMenu.Components.Constants)
local ReportModes = Constants.ReportModes
local ReportTypes = Constants.ReportTypes
local SelectInSceneReportMenu = require(AbuseReportMenu.Components.SelectInSceneReportMenu)
local ReportPersonMenuItemsContainer = require(AbuseReportMenu.Components.Containers.ReportPersonMenuItemsContainer)
local ReportExperienceMenuItemsContainer = require(AbuseReportMenu.Components.Containers.ReportExperienceMenuItemsContainer)
local ReportAnythingAnalytics = require(AbuseReportMenu.ReportAnything.Utility.ReportAnythingAnalytics)
local ReportAbuseAnalytics = require(AbuseReportMenu.Analytics.ReportAbuseAnalytics)
local AnnotationModal = require(AbuseReportMenu.ReportAnything.Components.AnnotationModal)
local ModalBasedSelectorDialogController = require(AbuseReportMenu.Components.ModalBasedSelectorDialogController)
local Localization = require(CorePackages.Workspace.Packages.InExperienceLocales).Localization
local LuauPolyfill = require(CorePackages.Packages.LuauPolyfill)
local setTimeout = LuauPolyfill.setTimeout

local LocalizationProvider = require(CorePackages.Workspace.Packages.Localization).LocalizationProvider
local useLocalization = require(CorePackages.Workspace.Packages.Localization).Hooks.useLocalization
local useReportAnythingWithScreenshot = require(AbuseReportMenu.Hooks.useReportAnythingWithScreenshot)
local getMenuItemSizings = require(AbuseReportMenu.Utility.getMenuItemSizings)
local analyticsReducer = require(AbuseReportMenu.Reducers.analyticsReducer)
local createCleanup = require(AbuseReportMenu.Components.createCleanup)

local useTokens = Foundation.Hooks.useTokens
local Text = Foundation.Text
local View = Foundation.View

local DsaIllegalContentReporting = require(CorePackages.Workspace.Packages.DsaIllegalContentReporting)
local isShowEUDSAIllegalContentReportingLink = DsaIllegalContentReporting.isShowEUDSAIllegalContentReportingLink
local DSAReportLink = DsaIllegalContentReporting.DSAReportLink
local isShowUKOSAIllegalContentReportingLink = DsaIllegalContentReporting.isShowUKOSAIllegalContentReportingLink
local OSAReportLink = DsaIllegalContentReporting.OSAReportLink
local isShowGenericIllegalContentReportingLink = DsaIllegalContentReporting.isShowGenericIllegalContentReportingLink
local GenericReportLink = DsaIllegalContentReporting.GenericReportLink
local getTakeItDownReportLinkVisibility = DsaIllegalContentReporting.getTakeItDownReportLinkVisibility
local TakeItDownReportLink = DsaIllegalContentReporting.TakeItDownReportLink

local FocusNavigationUtils = require(CorePackages.Workspace.Packages.FocusNavigationUtils)
local FocusRoot = FocusNavigationUtils.FocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local isAbuseReportMenuOpenCloseSignalEnabled = require(AbuseReportMenu.Flags.isAbuseReportMenuOpenCloseSignalEnabled)

local FIntAbuseReportTabClearCapturedScreenshotOnCloseFixDelay = require(AbuseReportMenu.Flags.FIntAbuseReportTabClearCapturedScreenshotOnCloseFixDelay)

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FStringReportMenuIXPLayer = SharedFlags.FStringReportMenuIXPLayer
local FStringSelectInSceneIXPField = SharedFlags.FStringSelectInSceneIXPField
local FFlagHighlightModePreciseSelectionEnabled = SharedFlags.FFlagHighlightModePreciseSelectionEnabled
local FFlagHideShortcutsOnReportDropdown = require(AbuseReportMenu.Flags.FFlagHideShortcutsOnReportDropdown)

local defineFastFlag = game:DefineFastFlag("AbuseReportTabClearCapturedScreenshotOnCloseFix", false)

local FFlagMigrateAllOsaMessagingToCentralService = require(CorePackages.Workspace.Packages.SharedFlags).FFlagMigrateAllOsaMessagingToCentralService
local defineFastFlag2 = game:DefineFastFlag("IEMReportScrollingFix", false)
local FFlagReportFocusNavIEMButtons = require(AbuseReportMenu.Flags.FFlagReportFocusNavIEMButtons)
local FFlagIEMTabFocusNav = SharedFlags.FFlagIEMTabFocusNav
local FFlagAddTakeItDownReportLinkToSurfaces = SharedFlags.FFlagAddTakeItDownReportLinkToSurfaces

local isShowSelectInSceneReportMenu = require(AbuseReportMenu.Utility.isShowSelectInSceneReportMenu)

local InGameAssetReporting = require(CorePackages.Workspace.Packages.InGameAssetReporting)
local getHighlightModeVariant = InGameAssetReporting.getHighlightModeVariant

local UIBlox = require(CorePackages.Packages.UIBlox)
local SegmentedControl = UIBlox.App.Control.SegmentedControl

local list = { ReportModes.Classic, ReportModes.SelectInScene }
local list2 = { ReportTypes.Person, ReportTypes.Experience }

local function isInSelectInSceneExperiment() -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		return IXPService:GetUserLayerVariables(FStringReportMenuIXPLayer)
	end)
	if not success or not result or result[FStringSelectInSceneIXPField] == nil then
		return false
	end

	IXPService:LogUserLayerExposure(FStringReportMenuIXPLayer)
	return result[FStringSelectInSceneIXPField]
end

local function fn(props)
	local isReportTabVisible, setIsReportTabVisible = React.useState(false)
	local selectedTabIndex, setSelectedTabIndex = React.useState(1)
	local state, setState = React.useState(1)
	local preselectedPlayer, setPreselectedPlayer = React.useState(nil)
	local menuWidth, setMenuWidth = React.useState(0)
	local isSelectionDisabled, setIsSelectionDisabled = React.useState(false)
	local state2, setState2 = React.useState(false)
	local state3, setState3 = React.useState(true)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)

	local viewportDimension, setViewportDimension = React.useState({ width = 0, height = 0 })
	local isSmallPortraitViewport = viewportDimension.width < viewportDimension.height and viewportDimension.width < 700

	local analyticsState, analyticsDispatch = React.useReducer(analyticsReducer, Constants.AnalyticsInitialState)
	local item = list[selectedTabIndex]
	local item2 = list2[state]
	local callback = React.useCallback(
		createCleanup(analyticsState, analyticsDispatch, setPreselectedPlayer, item2),
		{ analyticsState, state }
	)

	local reportAnythingState, reportAnythingDispatch = useReportAnythingWithScreenshot(
		isReportTabVisible,
		props.hideReportTab,
		props.showReportTab,
		callback
	)

	local menuItemSizings = getMenuItemSizings()
	local tokens = useTokens()

	local localization = useLocalization(Constants.localizationKeys)

	React.useEffect(function()
		props.registerOnReportTabDisplayed(function()
			setIsReportTabVisible(true)

			if isAbuseReportMenuOpenCloseSignalEnabled() and reportAnythingState.screenshotContentId ~= "" then
				SafetyService:ReportMenuTabOpen()
			end
		end)
		props.registerOnReportTabHidden(function()
			setIsReportTabVisible(false)
			AnnotationModal.unmountAnnotationPage()

			ModalBasedSelectorDialogController.unmountModalSelector()
			if isAbuseReportMenuOpenCloseSignalEnabled() then
				SafetyService:ReportMenuTabClose()
			end
		end)
		props.registerSetNextPlayerToReport(function(p)
			setPreselectedPlayer(p)
		end)
		props.registerOnMenuWidthChange(function(p)
			setMenuWidth(p)
		end)
		props.registerOnSettingsHidden(function()
			if defineFastFlag then
				setTimeout(function()
					if ReportAbuseAnalytics:getAbuseReportSessionEntryPoint() == "" then
						reportAnythingDispatch({ type = Constants.ReportAnythingActions.ClearAll })
					end
				end, FIntAbuseReportTabClearCapturedScreenshotOnCloseFixDelay)
			elseif ReportAbuseAnalytics:getAbuseReportSessionEntryPoint() == "" then
				reportAnythingDispatch({ type = Constants.ReportAnythingActions.ClearAll })
			end
		end)
	end, { reportAnythingState })

	React.useEffect(function()
		if isReportTabVisible then
			local players = Players:GetPlayers()
			if #players <= 1 then
				setIsSelectionDisabled(true)
				setState(2)
			else
				setState(1)
				setIsSelectionDisabled(false)
			end
		else
			setState(0)

			setSelectedTabIndex(1)

			setState2(false)
		end
	end, { isReportTabVisible })

	React.useEffect(function()
		if isReportTabVisible then
			analyticsDispatch({
				type = Constants.AnalyticsActions.SetMenuOpenedTimestamp,
				timestamp = math.floor(workspace:GetServerTimeNow() * 1000),
			})

			ReportAbuseAnalytics:startAbuseReportSession("ReportPage")
			if isShowSelectInSceneReportMenu(analyticsDispatch) and isInSelectInSceneExperiment() then -- inferred equivalent call
				setState2(true)
			end
		end

		local currentCamera = game.Workspace.CurrentCamera
		if currentCamera ~= nil then
			local viewportSize = currentCamera.ViewportSize
			setViewportDimension({ width = viewportSize.X, height = viewportSize.Y })
			analyticsDispatch({
				type = Constants.AnalyticsActions.SetViewportInformation,
				viewportSizeX = viewportSize.X,
				viewportSizeY = viewportSize.Y,
			})
		end
	end, { isReportTabVisible, menuWidth })

	if FFlagReportFocusNavIEMButtons then
		React.useEffect(function()
			if not isReportTabVisible then
				return
			end

			local function isMenuSelected(): boolean -- 2 equivalent calls inferred from this helper
				local getSettingsHubRef = props.getSettingsHubRef
				local settingsHubRef = getSettingsHubRef and getSettingsHubRef()
				local menuContainer = settingsHubRef and settingsHubRef.MenuContainer
				return GuiService.SelectedCoreObject ~= nil
					and menuContainer ~= nil
					and GuiService.SelectedCoreObject:IsDescendantOf(menuContainer)
			end

			setState3(not isMenuSelected()) -- inferred equivalent call

			local selectedCoreObjectChangedConnection = GuiService:GetPropertyChangedSignal("SelectedCoreObject")
				:Connect(function()
					setState3(not isMenuSelected()) -- inferred equivalent call
				end)

			return function()
				selectedCoreObjectChangedConnection:Disconnect()
			end
		end, { isReportTabVisible, props.getSettingsHubRef })
	end

	if FFlagIEMTabFocusNav then
		React.useEffect(
			function()
				if not isReportTabVisible then
					return
				end

				local firstSelectableObjects
				if ref.current and ref.current.tabRefs then
					firstSelectableObjects = {
						ref.current.tabRefs[1].current:FindFirstChild("Tab"),
						ref.current.tabRefs[2].current:FindFirstChild("Tab"),
					}
				end
				if props.setFirstSelectableObjects and firstSelectableObjects then
					props.setFirstSelectableObjects(firstSelectableObjects)
				end
			end,
			{ isReportTabVisible, ref, props.setFirstSelectableObjects, state2 }
		)
	end

	if not isReportTabVisible then
		return nil
	end

	local menuItems

	local utilityProps = {
		onReportComplete = props.onReportComplete,
		onDropdownMenuOpenChange = if FFlagHideShortcutsOnReportDropdown then props.onDropdownMenuOpenChange else nil,
		reportAnythingAnalytics = ReportAnythingAnalytics,
		reportAnythingState = reportAnythingState,
		reportAnythingDispatch = reportAnythingDispatch,
		hideReportTab = props.hideReportTab,
		isReportTabVisible = isReportTabVisible,
		showReportSentPage = props.showReportSentPage,
		analyticsState = analyticsState,
		analyticsDispatch = analyticsDispatch,
		preselectedPlayer = preselectedPlayer,
		setPreselectedPlayer = setPreselectedPlayer,
		menuWidth = menuWidth,
		viewportDimension = viewportDimension,
		setLastSelectableObjects = if FFlagReportFocusNavIEMButtons then props.setLastSelectableObjects else nil,
	}

	if item2 == ReportTypes.Person then
		menuItems = React.createElement(ReportPersonMenuItemsContainer, {
			utilityProps = utilityProps,
			isSmallPortraitViewport = isSmallPortraitViewport,
		})
	elseif item2 == ReportTypes.Experience then
		menuItems = React.createElement(ReportExperienceMenuItemsContainer, {
			utilityProps = utilityProps,
			isSmallPortraitViewport = isSmallPortraitViewport,
		})
	end

	return React.createElement("Frame", {
		ref = ref2,
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 0),
		Position = UDim2.new(0, 0, 0, menuItemSizings.TopPadding),
	}, {
		FocusNavigationCoreScriptsWrapper = React.createElement(FocusRoot, {
			surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.RouterView,
			frameProps = {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
			},
			isIsolated = if defineFastFlag2 then nil else true,
			isAutoFocusRoot = not FFlagReportFocusNavIEMButtons or state3,
			shouldRestoreFocus = not FFlagReportFocusNavIEMButtons,
		}, {
			[Constants.AbuseReportMenuPlaceholderFrame] = React.createElement("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
			}, {
				MenuLayoutFrame = React.createElement("Frame", {
					BackgroundTransparency = 1,
					AutomaticSize = Enum.AutomaticSize.Y,
					Size = UDim2.new(1, 0, 0, 0),
				}, {
					Layout = React.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Vertical,
						SortOrder = Enum.SortOrder.LayoutOrder,
						HorizontalAlignment = 0,
						Padding = UDim.new(0, 12),
					}),
					Padding = React.createElement("UIPadding", {
						PaddingTop = UDim.new(0, menuItemSizings.ItemPadding),
						PaddingBottom = UDim.new(0, menuItemSizings.ItemPadding),
					}),
					SelectInSceneToggleFrame = if state2
						then React.createElement("Frame", {
							BackgroundTransparency = 1,
							AutomaticSize = Enum.AutomaticSize.XY,
							Position = UDim2.new(0.5, 0, 0, 0),
							AnchorPoint = Vector2.new(0.5, 0),
							LayoutOrder = 0,
						}, {
							SelectInSceneToggle = React.createElement(SegmentedControl, {
								onTabActivated = function(p)
									setSelectedTabIndex(p)
								end,
								selectedTabIndex = selectedTabIndex,
								tabs = {
									{ tabName = localization.BuildAReport },
									{ tabName = localization.SelectInScene },
								},
								width = UDim.new(0, menuWidth),
								ref = if FFlagIEMTabFocusNav then ref else nil,
							}),
						})
						else nil,

					Menu = if item == ReportModes.SelectInScene
						then React.createElement(SelectInSceneReportMenu, {
							hideReportTab = props.hideReportTab,
							variant =
								if FFlagHighlightModePreciseSelectionEnabled then getHighlightModeVariant() else nil,
						})
						elseif item == ReportModes.Classic then React.createElement("Frame", {
							BackgroundTransparency = 1,
							AutomaticSize = Enum.AutomaticSize.Y,
							Size = UDim2.new(1, 0, 0, 0),
							LayoutOrder = 1,
						}, {
							Layout = React.createElement("UIListLayout", {
								FillDirection = Enum.FillDirection.Vertical,
								SortOrder = Enum.SortOrder.LayoutOrder,
								Padding = UDim.new(0, menuItemSizings.ItemPadding),
							}),
							ReportTypeSelector = React.createElement(ReportTypeSelector, {
								label = localization.ReportType,
								abuseType = localization[list2[state]],
								layoutOrder = 0,
								utilityProps = utilityProps,
								isSelectionDisabled = isSelectionDisabled,
								menuWidth = menuWidth,
								isSmallPortraitViewport = isSmallPortraitViewport,
								onClickLeft = function()
									reportAnythingDispatch({
										type = Constants.ReportAnythingActions.ClearAnnotationFlowProperties,
									})
									analyticsDispatch({
										type = Constants.AnalyticsActions.IncrementExperiencePersonChanged,
									})

									setState((state - 1 - 1) % #list2 + 1)
								end,
								onClickRight = function()
									reportAnythingDispatch({
										type = Constants.ReportAnythingActions.ClearAnnotationFlowProperties,
									})
									analyticsDispatch({
										type = Constants.AnalyticsActions.IncrementExperiencePersonChanged,
									})

									setState((state - 1 + 1) % #list2 + 1)
								end,
							}),
							MenuItemsContainer = React.createElement("Frame", {
								BackgroundTransparency = 1,
								LayoutOrder = 1,
								AutomaticSize = Enum.AutomaticSize.Y,
								Size = UDim2.new(1, 0, 0, 0),
							}, { MenuItems = menuItems }),
							FooterFrame = React.createElement(
								View,
								{ tag = "size-full-0 auto-y", LayoutOrder = 2 },
								{
									TextFrame = React.createElement(
										View,
										{ tag = "size-full col align-x-left gap-small padding-top-medium" },
										{
											Divider = React.createElement(View, {
												tag = "size-full-0 stroke-muted padding-top-medium",
												LayoutOrder = 1,
											}),
											InfoText = React.createElement(Text, {
												Text = if isShowUKOSAIllegalContentReportingLink()
													then localization.FooterInformation2
													else localization.FooterInformation1,
												fontStyle = tokens.Typography.BodySmall,
												textStyle = tokens.Color.Content.Muted,
												TextWrapped = true,
												TextXAlignment = Enum.TextXAlignment.Left,
												tag = "auto-xy",
												LayoutOrder = 2,
											}),
										}
									),
								}
							),
							DSALinkFrame = if not FFlagMigrateAllOsaMessagingToCentralService and isShowEUDSAIllegalContentReportingLink()
								then React.createElement("Frame", {
									BackgroundTransparency = 1,
									LayoutOrder = 3,
									AutomaticSize = Enum.AutomaticSize.Y,
									Size = UDim2.new(1, 0, 0, 0),
								}, {
									DSALink = React.createElement(DSAReportLink),
								})
								else nil,

							OSALinkFrame = if not FFlagMigrateAllOsaMessagingToCentralService and isShowUKOSAIllegalContentReportingLink()
								then React.createElement(
									View,
									{ tag = "size-full-0 auto-y", LayoutOrder = 3 },
									{
										OSALink = React.createElement(OSAReportLink),
									}
								)
								else nil,

							GenericIllegalContentReportLink = if FFlagMigrateAllOsaMessagingToCentralService and isShowGenericIllegalContentReportingLink()
								then React.createElement(
									View,
									{ tag = "size-full-0 auto-y", LayoutOrder = 3 },
									React.createElement(GenericReportLink)
								)
								else nil,

							TakeItDownReportLink = if FFlagAddTakeItDownReportLinkToSurfaces and getTakeItDownReportLinkVisibility()
								then React.createElement(TakeItDownReportLink, { layoutOrder = 4 })
								else nil,
						})
						else nil,
				}),
			}),
		}),
	})
end

local function LegacyAbuseReportMenu(props)
	local localization = Localization.new(LocalizationService.RobloxLocaleId)
	return React.createElement(CoreScriptsRootProvider, {}, {
		LocalizationProvider = React.createElement(LocalizationProvider, {
			localization = localization,
		}, {
			[Constants.LegacyAbuseReportMenuRootName] = React.createElement(fn, props),
		}),
	})
end

return LegacyAbuseReportMenu