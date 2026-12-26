local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local ContextActionService = game:GetService("ContextActionService")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
game:GetService("Players")
local VRService = game:GetService("VRService")
local TextChatService = game:GetService("TextChatService")
local TweenService = game:GetService("TweenService")

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)

local Signals = require(CorePackages.Packages.Signals)
local Display = require(CorePackages.Workspace.Packages.Display)

local Foundation = require(CorePackages.Packages.Foundation)
local Image = Foundation.Image
local View = Foundation.View

local withFoundationOrUIBloxStyle = require(CorePackages.Workspace.Packages.CoreGuiCommon).withFoundationOrUIBloxStyle

local Roact = require(CorePackages.Packages.Roact)
local React = require(CorePackages.Packages.React)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)
local UIBlox = require(CorePackages.Packages.UIBlox)
local Interactable = UIBlox.Core.Control.Interactable
local ControlState = UIBlox.Core.Control.Enum.ControlState
local ImageSetButton = UIBlox.Core.ImageSet.ImageSetButton
local UniversalAppPolicy = require(CorePackages.Workspace.Packages.UniversalAppPolicy)

local FFlagCoreUiMigrateUIBloxToFoundation = SharedFlags.FFlagCoreUiMigrateUIBloxToFoundation
local FFlagEnableTeamTestLua = SharedFlags.FFlagEnableTeamTestLua

local Images = UIBlox.App.ImageSet.Images

local image = FFlagCoreUiMigrateUIBloxToFoundation and "icons/controls/close-ingame"
	or Images["icons/controls/close-ingame"]
local SelectionCursorProvider = UIBlox.App.SelectionImage.SelectionCursorProvider
local BuildExperience = require(CorePackages.Workspace.Packages.BuildExperience)
local BuildModeLaunch = require(CorePackages.Workspace.Packages.BuildExperiencePlaytestLaunch.BuildModeLaunch)
local Songbird = require(CorePackages.Workspace.Packages.Songbird)

local CoreScriptsRoactCommon = require(CorePackages.Workspace.Packages.CoreScriptsRoactCommon)
local Traversal = CoreScriptsRoactCommon.Traversal

local CoreGuiCommon = require(CorePackages.Workspace.Packages.CoreGuiCommon)
local Stores = CoreGuiCommon.Stores
local withLocalization = require(CorePackages.Workspace.Packages.Localization).withLocalization

local Constants = require(
	RobloxGui.Modules:WaitForChild("InGameMenu"):WaitForChild("Resources"):WaitForChild("Constants")
)
local SettingsHub = require(RobloxGui.Modules.Settings.SettingsHub)
local SettingsShowSignal = require(CorePackages.Workspace.Packages.CoreScriptsCommon).SettingsShowSignal

local Presentation = script.Parent.Presentation
local BuildPillMenuPortalHost = BuildExperience.BuildPillMenuPortalHost
local MenuIcon = require(Presentation.MenuIcon)
local ChatIcon = require(Presentation.ChatIcon)
local MoreMenu = require(Presentation.MoreMenu)
local HealthBar = require(Presentation.HealthBar)
local HurtOverlay = require(Presentation.HurtOverlay)
local GamepadNavigationDialog = require(Presentation.GamepadNavigationDialog)
local HeadsetMenu = require(Presentation.HeadsetMenu)
local HeadsetDisconnectDialog = CoreGuiCommon.Components.HeadsetDisconnectDialog
local PlaytestModeTooltip = require(Presentation.PlaytestModeTooltip)
local UnpublishedPlaytestModeTooltip = BuildExperience.UnpublishedPlaytestModeTooltip

local TraversalBackButton = require(script.Parent.TraversalBackButton)

local Chrome = script.Parent.Parent.Parent.Chrome

local Enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled
local PlaytestModeThemeProvider = require(Chrome.ChromeShared.Unibar.PlaytestModeThemeProvider)
local FFlagEnablePlaytestModeUnibar = SharedFlags.FFlagEnablePlaytestModeUnibar
local FFlagUseUIOverlayForCloudPlay = SharedFlags.FFlagUseUIOverlayForCloudPlay

local FFlagEnableUISelector = CoreGuiCommon.Flags.FFlagEnableUISelector

local FFlagAppNavMyStatsTab = SharedFlags.FFlagAppNavMyStatsTab
local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls
local FFlagTopBarSignalizeKeepOutAreas = CoreGuiCommon.Flags.FFlagTopBarSignalizeKeepOutAreas

local FFlagAddUILessMode = SharedFlags.FFlagAddUILessMode
local FIntAddUILessModeVariant = SharedFlags.FIntAddUILessModeVariant
local duration = game:DefineFastInt("UILessTooltipDuration", 10)

local FFlagTopBarSignalizeMenuOpen = CoreGuiCommon.Flags.FFlagTopBarSignalizeMenuOpen
local FFlagTopBarSignalizeScreenSize = CoreGuiCommon.Flags.FFlagTopBarSignalizeScreenSize

local FFlagAddTraversalBackButton = Traversal.Flags.FFlagAddTraversalBackButton
local defineFastFlag = game:DefineFastFlag("UseNewHeadsetDisconnectDialog", false)
local InExperienceShop = require(CorePackages.Workspace.Packages.InExperienceShop)
local FFlagEnableInExperienceShop = SharedFlags.FFlagEnableInExperienceShop
local v = InExperienceShop.FFlagEnableExperienceShopGlobalIcon and FFlagEnableInExperienceShop

local FFlagCenterInExperienceShopWindow = InExperienceShop.FFlagCenterInExperienceShopWindow
local FFlagExperienceShopNewIconography = InExperienceShop.FFlagExperienceShopNewIconography
local FFlagEnableFreeTrialTopBarChip = InExperienceShop.FFlagEnableFreeTrialTopBarChip
local ShopGlobalIcon = InExperienceShop.ShopGlobalIcon
local FreeTrialChipHost = require(Presentation.FreeTrialChipHost)
local FFlagTopBarShopIconV2 = require(script.Parent.Parent.Flags.FFlagTopBarShopIconV2)
local ShopIcon
if FFlagTopBarShopIconV2 then
	ShopIcon = require(Presentation.ShopIcon)
end

local isSideSheetEnabled = require(CorePackages.Workspace.Packages.InExperienceSideSheetUtils.isSideSheetEnabled)

local fFlagExperienceAgeRatingBadge = require(CorePackages.Workspace.Packages.InExperienceTopBar).Flags.FFlagExperienceAgeRatingBadge

local ExperienceAgeRatingBadge = require(CorePackages.Workspace.Packages.InExperienceTopBar.ExperienceAgeRatingBadge)
local InExperienceCloudPlay = CorePackages.Workspace.Packages.InExperienceCloudPlay
local FFlagEnableRestyleTopBar = require(InExperienceCloudPlay.FFlagEnableRestyleTopBar)
local RestyleTimer = if FFlagEnableRestyleTopBar then require(Presentation.RestyleTimer) else nil
local ExperienceAgeRatingPolicy = require(script.Parent.Parent.ExperienceAgeRatingPolicy)

local isInExperienceUIVREnabled = require(CorePackages.Workspace.Packages.SharedExperimentDefinition).isInExperienceUIVREnabled
local isSpatial = require(CorePackages.Workspace.Packages.AppCommonLib).isSpatial

local FFlagShowSwitchServerButton = SharedFlags.FFlagShowSwitchServerButton
local isPioneerLaunch = require(CorePackages.Workspace.Packages.PioneerUtils).isPioneerLaunch
local v2 = isSideSheetEnabled and (FFlagShowSwitchServerButton or isPioneerLaunch())
local SwitchServer = require(CorePackages.Workspace.Packages.SwitchServer)
local SwitchServerConfirmation = SwitchServer.SwitchServerConfirmation
local GetSwitchServerStore = SwitchServer.GetSwitchServerStore

local Unibar
local KeepOutAreasHandler
local Analytics
if Enabled() then
	Unibar = require(Chrome.ChromeShared.Unibar)
end
if game:GetEngineFeature("InGameChromeSignalAPI") then
	KeepOutAreasHandler = require(Chrome.ChromeShared.Service.KeepOutAreasHandler)
	if Enabled() then
		Analytics = require(Chrome.ChromeShared.Analytics)
	end
end

local LocalStore
local UnibarConstants
local CommonIcon
if Enabled() then
	LocalStore = require(Chrome.ChromeShared.Service.LocalStore)
	UnibarConstants = require(Chrome.ChromeShared.Unibar.Constants)
	if v then
		CommonIcon = require(Chrome.Integrations.CommonIcon)
	end
end

local enabled = FFlagTopBarShopIconV2 and FFlagAddTraversalBackButton and Enabled()

local Connection = require(script.Parent.Connection)

local parent = Presentation.Parent.Parent
local Constants2 = require(parent.Constants)
local SetScreenSize = require(parent.Actions.SetScreenSize)
local SetKeepOutArea = require(parent.Actions.SetKeepOutArea)
local RemoveKeepOutArea = require(parent.Actions.RemoveKeepOutArea)
local MenuIconContext = if Enabled() and (FFlagEnableConsoleExpControls or fFlagExperienceAgeRatingBadge)
	then require(script.Parent.MenuIconContext)
	else nil

local GamepadMenu
local GamepadConnector
local FFlagAddMenuNavigationToggleDialog
local MenuNavigationToggleDialog
if Enabled() and FFlagEnableConsoleExpControls then
	GamepadConnector = require(script.Parent.GamepadConnector)
	FFlagAddMenuNavigationToggleDialog = SharedFlags.FFlagAddMenuNavigationToggleDialog
	MenuNavigationToggleDialog = require(Presentation.GamepadMenu.MenuNavigationToggleDialog)
else
	GamepadMenu = require(Presentation.GamepadMenu)
end

local FFlagResponsiveUnitsDeprecateTenFoot = SharedFlags.FFlagResponsiveUnitsDeprecateTenFoot
local TenFootInterface = require(RobloxGui.Modules.TenFootInterface)
local isNewInGameMenuEnabled = require(RobloxGui.Modules.isNewInGameMenuEnabled)
local isNewTiltIconEnabled = require(RobloxGui.Modules.isNewTiltIconEnabled)
local FFlagGamepadNavigationDialogABTest = require(parent.Flags.FFlagGamepadNavigationDialogABTest)
local GetFFlagEnableCrossExpVoice = SharedFlags.GetFFlagEnableCrossExpVoice

local PartyMicBinder = require(script.Parent.Parent.Parent.Chrome.Integrations.Party.PartyMicBinder)

local GetFFlagFixSeamlessVoiceIntegrationWithPrivateVoice = SharedFlags.GetFFlagFixSeamlessVoiceIntegrationWithPrivateVoice

local JoinVoiceBinder

if
	game:GetEngineFeature("VoiceChatSupported")
	and GetFFlagFixSeamlessVoiceIntegrationWithPrivateVoice()
	and Enabled()
then
	JoinVoiceBinder = require(script.Parent.Parent.Parent.Chrome.Integrations.JoinVoiceBinder)
end

local default = require(RobloxGui.Modules.VoiceChat.VoiceChatServiceManager).default
local VoiceStateContext = require(RobloxGui.Modules.VoiceChat.VoiceStateContext)

local enabled2 = Enabled()

local v3 = if isInExperienceUIVREnabled and Enabled()
	then require(script.Parent.VRBottomUnibar)
	else require(RobloxGui.Modules.VR.VRBottomBar.VRBottomBar)

local function selectMenuOpen(p)
	return p.displayOptions.menuOpen or p.displayOptions.inspectMenuOpen
end

local function canShowAssistantBuild() -- 2 equivalent calls inferred from this helper
	return BuildModeLaunch:hasBuildMode() and not VRService.VREnabled
end

local TopBarApp = Roact.PureComponent:extend("TopBarApp")

TopBarApp.validateProps = t.strictInterface({
	menuOpen = if FFlagTopBarSignalizeMenuOpen then nil else t.optional(t.boolean),
	inspectMenuOpen = if FFlagTopBarSignalizeMenuOpen then nil else t.optional(t.boolean),

	setScreenSize = if FFlagTopBarSignalizeScreenSize then nil else t.callback,
	setKeepOutArea = if FFlagTopBarSignalizeKeepOutAreas then nil else t.callback,
	removeKeepOutArea = if FFlagTopBarSignalizeKeepOutAreas then nil else t.callback,
	showGameAgeRating = t.optional(t.boolean),
})

function TopBarApp:init()
	self.unibarRightSidePosition, self.setUnibarRightSidePosition = Roact.createBinding(UDim2.new())
	self.closeButtonState, self.setCloseButtonState = Roact.createBinding(false)
	self.disposeUiScaleEffect = Signals.createEffect(function(p)
		local displayStore = Display.GetDisplayStore(p)
		self:setState({ UiScale = displayStore.getUIScale(p) })
	end)

	if FFlagAddUILessMode then
		self.uiLessStore = Stores.GetUILessStore(false)

		if FIntAddUILessModeVariant ~= 0 then
			self.uiLessTooltipVisible, self.setUILessTooltipVisible = Roact.createBinding(false)
			self.uiLessTooltipTransparency, self.setUILessTooltipTransparency = Roact.createBinding(0)

			function self.fadeOutUILessTooltip()
				local numberValue = Instance.new("NumberValue")
				numberValue.Value = 0
				numberValue:GetPropertyChangedSignal("Value"):Connect(function()
					self.setUILessTooltipTransparency(numberValue.Value)
				end)
				local goal = { Value = 1 }
				local tweenInfo = TweenInfo.new(0.5)
				self.uiLessTooltipTween = TweenService:Create(numberValue, tweenInfo, goal)

				self.uiLessTooltipTween.Completed:Connect(function()
					self.setUILessTooltipVisible(false)
					self.uiLessTooltipTween = nil
				end)

				self.uiLessTooltipTween:Play()
			end

			function self.cleanupUILessTooltip()
				if self.uiLessTooltipTween then
					self.uiLessTooltipTween:Cancel()
					self.uiLessTooltipTween = nil
				end
				if self.uiLessTooltipTimer then
					task.cancel(self.uiLessTooltipTimer)
					self.uiLessTooltipTimer = nil
				end
			end

			if self.uiLessStore.getUILessModeEnabled(false) then
				local flag = true
				if LocalStore then
					local loaded = LocalStore.loadForLocalPlayer(
						"NumExperiencesUserSeenUILessTooltipKey2"
					) or 0

					flag = loaded < UnibarConstants.MAX_NUM_UNIVERSES_SHOWN
					if flag then
						LocalStore.storeForLocalPlayer(
							"NumExperiencesUserSeenUILessTooltipKey2",
							loaded + 1
						)
					end
				end

				if flag then
					self.setUILessTooltipVisible(true)
					self.uiLessTooltipTimer = task.delay(duration, function()
						self.fadeOutUILessTooltip()
						self.uiLessTooltipTimer = nil
					end)
				end
			end

			local function fn(_, userInputState)
				if userInputState ~= Enum.UserInputState.Begin then
					return
				end

				if self.uiLessStore.getUILessModeEnabled(false) then
					if FIntAddUILessModeVariant == 1 then
						self.uiLessStore.setUIVisible(function(p): boolean
							if p == SettingsHub:GetVisibility() then
								SettingsHub:PopMenu(false, true, Constants.AnalyticsMenuOpenTypes.Keyboard)
							end
							return not p
						end)
						self.cleanupUILessTooltip()
						self.setUILessTooltipVisible(false)
					elseif FIntAddUILessModeVariant == 2 then
						self.uiLessStore.setUIVisible(function(flag)
							return not flag
						end)
						if SettingsHub:GetVisibility() then
							SettingsHub:PopMenu(false, true, Constants.AnalyticsMenuOpenTypes.Keyboard)
						end
						self.cleanupUILessTooltip()
						self.setUILessTooltipVisible(false)
					end
				else
					SettingsHub:PopMenu(false, true, Constants.AnalyticsMenuOpenTypes.Keyboard)
				end
			end

			ContextActionService:BindCoreAction("ToggleUILess", fn, false, Enum.KeyCode.Escape)
		end
	end

	if FFlagTopBarSignalizeMenuOpen then
		self.tiltMenuOpen, self.setTiltMenuOpen = Roact.createBinding(false)
		self.inspectMenuOpen, self.setInspectMenuOpen = Roact.createBinding(false)

		self.inspectMenuDisposeEffect = Signals.createEffect(function(p)
			local inspectAndBuyOpen = Stores.GetInspectAndBuyStore(p).getInspectAndBuyOpen(p)
			self.setInspectMenuOpen(inspectAndBuyOpen)
		end)

		SettingsShowSignal:connect(function(tiltMenuOpen)
			self.setTiltMenuOpen(tiltMenuOpen)
		end)
	end

	if FFlagTopBarSignalizeKeepOutAreas then
		self.keepOutAreasStore = CoreGuiCommon.Stores.GetKeepOutAreasStore(false)
	end
	if fFlagExperienceAgeRatingBadge then
		self:setState({ ageRatingSpatial = isSpatial() })
		self.ageRatingControlsVisible, self.setAgeRatingControlsVisible = React.createBinding(true)
		self.ageRatingControlsWidth, self.setAgeRatingControlsWidth = React.createBinding(0)
		function self.onAgeRatingControlsSizeChanged(guiObject)
			self.setAgeRatingControlsWidth(guiObject.AbsoluteSize.X)
		end
		function self.onAgeRatingUnibarAreaChanged(p: string, vector2: Vector2, vector2_2: Vector2)
			self.setAgeRatingControlsWidth(vector2_2.X)

			local setKeepOutArea
			if FFlagTopBarSignalizeKeepOutAreas then
				setKeepOutArea = self.keepOutAreasStore.setKeepOutArea
			else
				setKeepOutArea = self.props.setKeepOutArea
			end
			setKeepOutArea(p, vector2, vector2_2)
		end
		function self.onAgeRatingAreaChanged(guiObject)
			local setKeepOutArea
			if FFlagTopBarSignalizeKeepOutAreas then
				setKeepOutArea = self.keepOutAreasStore.setKeepOutArea
			else
				setKeepOutArea = self.props.setKeepOutArea
			end
			setKeepOutArea(
				ExperienceAgeRatingPolicy.keepOutAreaId,
				if guiObject then guiObject.AbsolutePosition else Vector2.zero,
				if guiObject then guiObject.AbsoluteSize else Vector2.zero
			)
		end
	end

	if FFlagEnableFreeTrialTopBarChip then
		local v4 = not GamepadConnector or GamepadConnector:getShowTopBar():get()
		self.freeTrialShowTopBar, self.setFreeTrialShowTopBar = React.createBinding(v4)
		local uiVisible = true
		if
			FFlagAddUILessMode
			and FIntAddUILessModeVariant ~= 0
			and self.uiLessStore
			and self.uiLessStore.getUILessModeEnabled(false)
		then
			uiVisible = self.uiLessStore.getUIVisible(false)
		end

		self.freeTrialUiVisible, self.setFreeTrialUiVisible = React.createBinding(uiVisible)
	end

	function self.onCloseBtnStateChange(_, closeButtonState)
		self.setCloseButtonState(closeButtonState)
	end
	if Enabled() then
		local Service = require(Chrome.Service)
		self:setState({ unibarAlignment = Service:orderAlignment():get() })

		if FFlagEnableConsoleExpControls then
			self.GamepadConnector = GamepadConnector
		end

		if FFlagEnableConsoleExpControls then
			self.unibarMenuRef = React.createRef()
			self.menuIconRef = Roact.createRef()
		end

		if v and not enabled then
			self.shopGlobalIconDisposeEffect = Signals.createEffect(function(p)
				local getShopGlobalIconStore = InExperienceShop.GetShopGlobalIconStore
				if not getShopGlobalIconStore then
					return
				end
				local shopGlobalIconStore = getShopGlobalIconStore(p)
				self:setState({
					shopGlobalIconEnabled = shopGlobalIconStore.getEnabled(p),
					shopGlobalStatusIndicatorEnabled = shopGlobalIconStore.getStatusIndicatorEnabled(p),
				})
			end)
			function self.onShopGlobalIconActivated()
				if FFlagCenterInExperienceShopWindow then
					require(Chrome.Integrations.InExperienceShop.ShopWindowLayout).toggleInExperienceShopWindow()
				else
					Service:toggleWindow(UnibarConstants.IN_EXPERIENCE_SHOP_ID)
				end
			end
			self.shopGlobalIconCleanup = InExperienceShop.initShopGlobalIcon and InExperienceShop.initShopGlobalIcon()
			local ChromeUtils = require(Chrome.ChromeShared.Service.ChromeUtils)
			self.shopIsActiveMappedSignal = ChromeUtils.MappedSignal.new(
				Service:onIntegrationStatusChanged(),
				function()
					return Service:isWindowOpen(UnibarConstants.IN_EXPERIENCE_SHOP_ID)
				end
			)
		end
	end

	self:setState({ chatVersion = TextChatService.ChatVersion })

	if not game:IsLoaded() then
		game.Loaded:Connect(function()
			self:setState({ chatVersion = TextChatService.ChatVersion })
		end)
	end

	if v2 then
		self.disposeSwitchServerEffect = Signals.createEffect(function(p)
			local switchServerStore = GetSwitchServerStore(false)
			self:setState({
				shouldEnableSwitchServer = switchServerStore.shouldEnableSwitchServer(p),
				isConfirmationOpen = switchServerStore.isConfirmationOpen(p),
			})
		end)
		self.setConfirmationOpen = GetSwitchServerStore(false).setConfirmationOpen
	end
end

function TopBarApp:didMount()
	if fFlagExperienceAgeRatingBadge then
		if GamepadConnector then
			local showTopBar = GamepadConnector:getShowTopBar()
			self.ageRatingVisibilityConnection = showTopBar:connect(function()
				self.setAgeRatingControlsVisible(showTopBar:get())
			end, true)
		end
		if FFlagAddUILessMode and FIntAddUILessModeVariant ~= 0 and self.uiLessStore then
			self.ageRatingVisibilityEffect = Signals.createEffect(function(p)
				if self.uiLessStore.getUILessModeEnabled(p) then
					self.setAgeRatingControlsVisible(self.uiLessStore.getUIVisible(p))
				end
			end)
		end
		self.ageRatingSpatialConnection = VRService:GetPropertyChangedSignal("VREnabled"):Connect(function()
			self:setState({ ageRatingSpatial = isSpatial() })
		end)
	end
	if FFlagEnableFreeTrialTopBarChip then
		if GamepadConnector then
			local showTopBar = GamepadConnector:getShowTopBar()
			self.freeTrialShowTopBarConnection = showTopBar:connect(function()
				self.setFreeTrialShowTopBar(showTopBar:get())
			end, true)
		end
		if FFlagAddUILessMode and FIntAddUILessModeVariant ~= 0 and self.uiLessStore then
			self.freeTrialUiVisibleEffect = Signals.createEffect(function(p)
				if self.uiLessStore.getUILessModeEnabled(p) then
					self.setFreeTrialUiVisible(self.uiLessStore.getUIVisible(p))
				else
					self.setFreeTrialUiVisible(true)
				end
			end)
		end
	end
	if Enabled() then
		local Service = require(Chrome.Service)
		self.orderAlignmentConnection = Service:orderAlignment():connect(function()
			self:setState({ unibarAlignment = Service:orderAlignment():get() })
		end)

		if v and not enabled then
			self.shopIsActiveConnection = Service:onIntegrationStatusChanged():connect(function()
				self:setState({
					shopGlobalIconIsActive = Service:isWindowOpen(UnibarConstants.IN_EXPERIENCE_SHOP_ID),
				})
			end)
		end

		if FFlagEnableConsoleExpControls then
			if not isSpatial() then
				self.GamepadConnector:connectToTopbar()
			end
			self.vrEnabledConnection = VRService:GetPropertyChangedSignal("VREnabled"):Connect(function()
				if isSpatial() then
					self.GamepadConnector:disconnectFromTopbar()
				else
					self.GamepadConnector:connectToTopbar()
				end
			end)
		end
	end
end

function TopBarApp:willUnmount()
	if self.ageRatingVisibilityConnection then
		self.ageRatingVisibilityConnection:disconnect()
	end
	if self.ageRatingVisibilityEffect then
		self.ageRatingVisibilityEffect()
	end
	if self.ageRatingSpatialConnection then
		self.ageRatingSpatialConnection:Disconnect()
	end
	if FFlagEnableFreeTrialTopBarChip then
		if self.freeTrialShowTopBarConnection then
			self.freeTrialShowTopBarConnection:disconnect()
		end
		if self.freeTrialUiVisibleEffect then
			self.freeTrialUiVisibleEffect()
		end
	end
	if Enabled() then
		if self.orderAlignmentConnection then
			self.orderAlignmentConnection:disconnect()
			self.orderAlignmentConnection = nil
		end

		if FFlagEnableConsoleExpControls then
			if self.vrEnabledConnection then
				self.vrEnabledConnection:Disconnect()
				self.vrEnabledConnection = nil
			end
			self.GamepadConnector:disconnectFromTopbar()
		end
	end

	if self.disposeUiScaleEffect then
		self.disposeUiScaleEffect()
	end

	if v and not enabled then
		if Enabled() and self.shopGlobalIconDisposeEffect then
			self.shopGlobalIconDisposeEffect()
		end

		if self.shopIsActiveConnection then
			self.shopIsActiveConnection:disconnect()
			self.shopIsActiveConnection = nil
		end

		if self.shopGlobalIconCleanup then
			self.shopGlobalIconCleanup()
			self.shopGlobalIconCleanup = nil
		end
	end

	if FFlagAddUILessMode then
		if self.uiLessStore then
			self.uiLessStore.cleanup()
		end
		if FIntAddUILessModeVariant ~= 0 then
			self.cleanupUILessTooltip()
			ContextActionService:UnbindCoreAction("ToggleUILess")
		end
	end

	if FFlagTopBarSignalizeMenuOpen then
		if self.tiltMenuDisposeEffect then
			self.tiltMenuDisposeEffect()
		end
		if self.inspectMenuDisposeEffect then
			self.inspectMenuDisposeEffect()
		end
	end

	if FFlagTopBarSignalizeKeepOutAreas and self.keepOutAreasStore then
		self.keepOutAreasStore.cleanup()
	end

	if v2 and self.disposeSwitchServerEffect then
		self.disposeSwitchServerEffect()
	end
end

function TopBarApp:render()
	return withFoundationOrUIBloxStyle(function(data)
		return {
			Theme = {
				Overlay = {
					Color = data.Color.Common.Scrim.Color3,
					Transparency = data.Color.Common.Scrim.Transparency,
				},
				BackgroundOnHover = {
					Color = data.Color.State.Hover.Color3,
					Transparency = data.Color.State.Hover.Transparency,
				},
				BackgroundOnPress = {
					Color = data.Color.State.Press.Color3,
					Transparency = data.Color.State.Press.Transparency,
				},
			},
			Tokens = {
				Color = {
					Extended = {
						White = { White_100 = data.Color.Extended.White.White_100 },
					},
				},
				Size = {
					Size_100 = data.Size.Size_100,
					Size_200 = data.Size.Size_200,
					Size_300 = data.Size.Size_300,
				},
				Radius = { Small = data.Radius.Small },
				FontSize = { FontSize_300 = data.FontSize.FontSize_300 },
				Global = {
					Color = { White = data.Color.Extended.White.White_100 },
					Space_50 = data.Size.Size_100,
					Space_100 = data.Size.Size_200,
					Space_150 = data.Size.Size_300,
					FontSize_50 = data.FontSize.FontSize_300,
				},
				Semantic = {
					Radius = { Small = data.Radius.Small },
				},
			},
		}
	end, function(p)
		return self:renderWithStyle(p)
	end)
end

function TopBarApp:renderUnibarFrame(enabled3: boolean, replacesAgeRating: boolean)
	if isInExperienceUIVREnabled and isSpatial() then
		return nil
	elseif FFlagEnableConsoleExpControls or fFlagExperienceAgeRatingBadge then
		return React.createElement(MenuIconContext.Provider, {
			value = {
				menuIconRef = self.menuIconRef,
				replacesAgeRating = replacesAgeRating,
			},
		}, {
			React.createElement(Unibar, {
				layoutOrder = 1,
				onAreaChanged = if fFlagExperienceAgeRatingBadge and not FFlagAddTraversalBackButton
					then self.onAgeRatingUnibarAreaChanged
					elseif FFlagTopBarSignalizeKeepOutAreas then self.keepOutAreasStore.setKeepOutArea
					else self.props.setKeepOutArea,

				onMinWidthChanged = if enabled
					then nil
					else function(xOffset: number)
						self.setUnibarRightSidePosition(UDim2.new(0, xOffset, 0, 0))
					end,
				menuRef = if enabled3 then self.unibarMenuRef else nil,
			}),
		})
	end
	return Roact.createElement(Unibar, {
		layoutOrder = 1,
		onAreaChanged = if FFlagTopBarSignalizeKeepOutAreas
			then self.keepOutAreasStore.setKeepOutArea
			else self.props.setKeepOutArea,

		onMinWidthChanged = if enabled
			then nil
			else function(xOffset: number)
				self.setUnibarRightSidePosition(UDim2.new(0, xOffset, 0, 0))
			end,
	})
end

function TopBarApp:renderWithStyle(p)
	-- never runs, left out: UDim.new(1, 0), .CornerRadius = .., .createElement("UICorner", ..)
	local enabled3 = Enabled()

	local horizontalAlignment = Enum.HorizontalAlignment.Right
	if self.state.unibarAlignment ~= nil then
		horizontalAlignment = self.state.unibarAlignment
	end
	local eligible = ExperienceAgeRatingPolicy.isEligible(
		self.props.showGameAgeRating,
		enabled3,
		horizontalAlignment == Enum.HorizontalAlignment.Left,
		if fFlagExperienceAgeRatingBadge then self.state.ageRatingSpatial else isSpatial()
	)

	local xOffset = Constants2.ScreenSideOffset * self.state.UiScale
	local yOffset = Constants2.TopBarHeight * self.state.UiScale
	local yOffset2 = Constants2.TopBarTopMargin * self.state.UiScale
	local leftGap = Constants2.TopBarPadding * self.state.UiScale

	local offset = if eligible and not enabled then (if v and self.state.shopGlobalIconEnabled then 0 else leftGap)
		elseif FFlagAppNavMyStatsTab and canShowAssistantBuild() then xOffset -- inferred equivalent call
		elseif enabled then leftGap
		elseif v and self.state.shopGlobalIconEnabled
		then 2 * UnibarConstants.UNIBAR_END_PADDING * self.state.UiScale
		else leftGap

	local product = Constants2.LegacyCloseMenuIconSize * self.state.UiScale
	local offset2 = Constants2.UnibarFrame.PaddingTop * self.state.UiScale
	local offset3 = Constants2.UnibarFrame.PaddingBottom * self.state.UiScale
	local offset4 = Constants2.UnibarFrame.PaddingLeft * self.state.UiScale
	local xOffset2 = Constants2.UnibarFrame.ExtendedSize * self.state.UiScale
	local menuOpen = if FFlagTopBarSignalizeMenuOpen then self.tiltMenuOpen else self.props.menuOpen

	if TenFootInterface:IsEnabled() and not Enabled() then
		xOffset = Constants2.ScreenSideOffsetTenFoot
		yOffset = Constants2.TopBarHeightTenFoot
	end

	local v4 = if FFlagTopBarSignalizeMenuOpen
		then Roact.joinBindings({ self.tiltMenuOpen, self.inspectMenuOpen }):map(function(list)
			return not (list[0] or list[1])
		end)
		else not (self.props.menuOpen or self.props.inspectMenuOpen)
	local visible = v4
	if FFlagEnableFreeTrialTopBarChip then
		local controls = Roact.joinBindings({
			showTopBar = self.freeTrialShowTopBar,
			uiVisible = self.freeTrialUiVisible,
		}):map(function(value)
			return value.showTopBar and value.uiVisible
		end)
		if FFlagTopBarSignalizeMenuOpen then
			visible = Roact.joinBindings({
				menu = v4,
				controls = controls,
			}):map(function(props)
				return props.menu and props.controls
			end)
		else
			visible = controls:map(function(value)
				return v4 and value
			end)
		end
	end

	local udim = UDim2.new(0, 0, 0, yOffset2)
	local yOffset3 = yOffset - yOffset2
	local udim_2 = UDim2.new(0, xOffset, 0, 0)
	local udim_3 = UDim2.new(1, -xOffset, 0, 0)
	local udim_4 = UDim2.new(1, -xOffset, 0, yOffset2)
	local udim_5 = UDim2.new(0, 0, 0.5, 0)

	local element = Roact.createElement(VoiceStateContext.Provider, {}, {
		VRBottomBar = VoiceStateContext.withVoiceState(function(p)
			return Roact.createElement(v3, {
				voiceChatServiceManager = default,
				voiceEnabled = p.voiceEnabled,
				voiceState = p.voiceState,
				showBadgeOver12 = if isInExperienceUIVREnabled then self.props.showGameAgeRating else nil,
			})
		end),
	})

	local icon = Roact.createElement(MenuIcon, {
		iconScale = if FFlagTopBarSignalizeMenuOpen then nil
			elseif self.props.menuOpen then Constants2.MenuIconOpenScale
			else 1,
		layoutOrder = 1,

		showBadgeOver12 = self.props.showGameAgeRating and not eligible,
		menuIconRef = if enabled3 and FFlagEnableConsoleExpControls then self.menuIconRef else nil,
		unibarMenuRef = if enabled3 and FFlagEnableConsoleExpControls then self.unibarMenuRef else nil,
		onAreaChanged = if FFlagTopBarSignalizeKeepOutAreas then self.keepOutAreasStore.setKeepOutArea else nil,
	})
	local menuIcon = Roact.createElement(SelectionCursorProvider, {}, { Icon = icon })
	if FFlagEnablePlaytestModeUnibar then
		menuIcon = Roact.createElement(PlaytestModeThemeProvider, nil, { MenuIcon = menuIcon })
	end

	local flag = true
	if isInExperienceUIVREnabled then
		flag = not isSpatial()
	end

	local ageRating = if eligible
		then React.createElement(View, {
			tag = "row align-y-center auto-x",
			Size = UDim2.fromOffset(0, Constants2.TopBarButtonHeight * self.state.UiScale),
			LayoutOrder = 3,
			padding = if enabled
				then {
					left = self.ageRatingControlsVisible:map(function(value)
						return UDim.new(0, if value then leftGap else 0)
					end),
				}
				else nil,

			ref = self.onAgeRatingAreaChanged,
			onAbsoluteSizeChanged = self.onAgeRatingAreaChanged,
			onAbsolutePositionChanged = self.onAgeRatingAreaChanged,
		}, {
			Badge = React.createElement(ExperienceAgeRatingBadge, {
				universeId = tostring(game.GameId),
			}),
		})
		else nil

	return Roact.createElement("ScreenGui", {
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		AutoLocalize = false,
		DisplayOrder = 6,

		[Roact.Change.AbsoluteSize] = if FFlagTopBarSignalizeScreenSize
			then nil
			else function(guiObject)
				self.props.setScreenSize(guiObject.AbsoluteSize)
			end,
	}, {
		Connection = Roact.createElement(Connection),
		PlaytestTooltip = if FFlagEnablePlaytestModeUnibar
			then Roact.createElement(PlaytestModeTooltip, { anchorRef = self.unibarMenuRef })
			else nil,

		UnpublishedPlaytestTooltip = if FFlagEnableTeamTestLua
			then Roact.createElement(UnpublishedPlaytestModeTooltip, {
				anchorRef = self.unibarMenuRef,
				isVisible = v4,
			})
			else nil,

		InExperienceUiSelector =
			if FFlagEnableUISelector then React.createElement(CoreGuiCommon.Components.InExperienceUiSelector) else nil,

		GamepadMenu = if not FFlagEnableConsoleExpControls
			then Roact.createElement(GamepadMenu, { chatVersion = self.state.chatVersion })
			else nil,

		MenuNavigationToggleDialog = if enabled3 and FFlagAddMenuNavigationToggleDialog and FFlagEnableConsoleExpControls
			then Roact.createElement(MenuNavigationToggleDialog, {
				Position = UDim2.fromScale(0.5, 0.1),
				GamepadConnector = if FFlagEnableConsoleExpControls then self.GamepadConnector else nil,
			})
			else nil,

		GamepadNavigationDialog =
			if FFlagGamepadNavigationDialogABTest then Roact.createElement(GamepadNavigationDialog) else nil,

		SwitchServerConfirmation = if v2 and self.state.shouldEnableSwitchServer and self.state.isConfirmationOpen
			then React.createElement(SwitchServerConfirmation, {
				setSwitchServerConfirmationOpen = self.setConfirmationOpen,
			})
			else nil,

		HeadsetMenu =
			if defineFastFlag then Roact.createElement(HeadsetDisconnectDialog) else Roact.createElement(HeadsetMenu),
		VRBottomBar = VRService.VREnabled and element or nil,
		KeepOutAreasHandler = if not FFlagTopBarSignalizeKeepOutAreas and KeepOutAreasHandler
			then Roact.createElement(KeepOutAreasHandler)
			else nil,

		FullScreenFrame = Roact.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			Visible = v4,
		}, {
			HurtOverlay = Roact.createElement(HurtOverlay),
		}),
		MenuIconHolder = if not isSideSheetEnabled and flag and isNewTiltIconEnabled()
			then Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Position = UDim2.new(0, xOffset, 0, yOffset2),
				Size = UDim2.new(1, 0, 0, yOffset3),
			}, { MenuIcon = menuIcon })
			else nil,

		UILessTooltip = if FFlagAddUILessMode and FIntAddUILessModeVariant ~= 0
			then withLocalization({
				uiLessTooltipTitle = Constants2.LocalizedKeys.UILessTooltipTitle,
				uiLessTooltipDescription = Constants2.LocalizedKeys.UILessTooltipDescription,
			})(function(p2)
				return Roact.createElement("Frame", {
					BackgroundColor3 = p.Tokens.Color.Extended.White.White_100.Color3,
					BorderSizePixel = 0,
					Position = UDim2.new(0, xOffset, 0, yOffset2),
					AutomaticSize = Enum.AutomaticSize.XY,
					BackgroundTransparency = self.uiLessTooltipTransparency,
					Visible = self.uiLessTooltipVisible,
					ZIndex = 10000,
					[Roact.Ref] = self.uiLessTooltip,
				}, {
					Padding = Roact.createElement("UIPadding", {
						PaddingTop = UDim.new(0, p.Tokens.Size.Size_200),
						PaddingBottom = UDim.new(0, p.Tokens.Size.Size_200),
						PaddingLeft = UDim.new(0, p.Tokens.Size.Size_300),
						PaddingRight = UDim.new(0, p.Tokens.Size.Size_300),
					}),
					Corner = Roact.createElement("UICorner", {
						CornerRadius = UDim.new(0, p.Tokens.Radius.Small),
					}),
					VerticalLayout = Roact.createElement("UIListLayout", {
						SortOrder = Enum.SortOrder.LayoutOrder,
						FillDirection = Enum.FillDirection.Vertical,
						Padding = UDim.new(0, p.Tokens.Size.Size_100),
					}),
					Title = Roact.createElement("TextLabel", {
						Text = p2.uiLessTooltipTitle,
						TextSize = p.Tokens.FontSize.FontSize_300,
						TextTransparency = self.uiLessTooltipTransparency,
						Font = Enum.Font.BuilderSansBold,
						AutomaticSize = Enum.AutomaticSize.XY,
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						LayoutOrder = 1,
					}),
					Description = Roact.createElement("TextLabel", {
						Text = p2.uiLessTooltipDescription,
						TextSize = p.Tokens.FontSize.FontSize_300,
						TextTransparency = self.uiLessTooltipTransparency,
						Font = Enum.Font.BuilderSans,
						AutomaticSize = Enum.AutomaticSize.XY,
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						LayoutOrder = 2,
					}),
				})
			end)
			else nil,

		LegacyCloseMenu = not Unibar and not isNewInGameMenuEnabled() and Roact.createElement("Frame", {
			BackgroundTransparency = 1,
			Position = UDim2.new(0, xOffset, 0, 0),
			Size = UDim2.new(1, 0, 0, yOffset),
			Visible = menuOpen,
		}, {
			CloseMenuButtonRound = Unibar and Roact.createElement(Interactable, {
				onStateChanged = self.onCloseBtnStateChange,
				Visible = not TenFootInterface:IsEnabled(),
				BackgroundTransparency = p.Theme.Overlay.Transparency,
				Position = udim_5,
				AnchorPoint = Vector2.new(0, 0.5),
				Size = UDim2.new(0, product, 0, product),
				BackgroundColor3 = p.Theme.Overlay.Color,
				[Roact.Event.Activated] = function()
					local SettingsHub = require(RobloxGui.Modules.Settings.SettingsHub)
					SettingsHub:ToggleVisibility()
				end,
			}, {
				UICorner = enabled3 and Roact.createElement("UICorner", {
					CornerRadius = UDim.new(1, 0),
				}) or nil,

				Line1 = Roact.createElement("Frame", {
					Name = "TopLine",
					Position = UDim2.new(0.5, 0, 0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0),
					Size = UDim2.new(0, 16, 0, 2),
					BorderSizePixel = 0,
					BackgroundColor3 = Color3.new(1, 1, 1),
					Rotation = 45,
				}),
				Line2 = Roact.createElement("Frame", {
					Name = "BottomLine",
					Position = UDim2.new(0.5, 0, 0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0),
					Size = UDim2.new(0, 16, 0, 2),
					BorderSizePixel = 0,
					BackgroundColor3 = Color3.new(1, 1, 1),
					Rotation = -45,
				}),

				StateOverlayRound = not enabled3 and Roact.createElement("Frame", {
					BackgroundTransparency = self.closeButtonState:map(function(value)
						if value == ControlState.Pressed then
							return p.Theme.BackgroundOnPress.Transparency
						elseif value == ControlState.Hover then
							return p.Theme.BackgroundOnHover.Transparency
						end
						return 1
					end),

					BackgroundColor3 = self.closeButtonState:map(function(value)
						if value == ControlState.Pressed then
							return p.Theme.BackgroundOnPress.Color
						elseif value == ControlState.Hover then
							return p.Theme.BackgroundOnHover.Color
						end

						return Color3.new(1, 1, 1)
					end),
					Size = UDim2.fromScale(1, 1),
					ZIndex = 2,
				}, { UICorner = nil }) or nil,
			}) or nil,

			CloseMenuButton = not Unibar and (if FFlagCoreUiMigrateUIBloxToFoundation then Roact.createElement(Image, {
				Visible = not TenFootInterface:IsEnabled(),
				Position = udim_5,
				AnchorPoint = Vector2.new(0, 0.5),
				Size = UDim2.new(0, product, 0, product),
				Image = image,
				onActivated = function()
					local SettingsHub = require(RobloxGui.Modules.Settings.SettingsHub)
					SettingsHub:ToggleVisibility()
				end,
			}) else Roact.createElement(ImageSetButton, {
				Visible = not TenFootInterface:IsEnabled(),
				BackgroundTransparency = 1,
				Position = udim_5,
				AnchorPoint = Vector2.new(0, 0.5),
				Size = UDim2.new(0, product, 0, product),
				Image = image,
				[Roact.Event.Activated] = function()
					local SettingsHub = require(RobloxGui.Modules.Settings.SettingsHub)
					SettingsHub:ToggleVisibility()
				end,
			})) or nil,
		}),

		SongbirdDebugAudio = Roact.createElement(Songbird.DebugAudioEmitters),

		UnibarLeftFrame = Unibar and horizontalAlignment == Enum.HorizontalAlignment.Left and Roact.createElement(
			"Frame",
			{
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, yOffset3),
				Position = udim_4,
				AnchorPoint = Vector2.new(1, 0),
			},
			{
				JoinVoiceBinder = if enabled3 and JoinVoiceBinder then Roact.createElement(JoinVoiceBinder) else nil,

				PartyMicBinder =
					if enabled3 and GetFFlagEnableCrossExpVoice() then Roact.createElement(PartyMicBinder) else nil,

				ChromeAnalytics = if Analytics then Roact.createElement(Analytics) else nil,
				Padding = Roact.createElement("UIPadding", {
					PaddingTop = UDim.new(0, offset2),
					PaddingBottom = UDim.new(0, offset3),
					PaddingLeft = if eligible
						then self.ageRatingControlsVisible:map(function(value)
							return UDim.new(0, if value then offset4 else 2 * xOffset)
						end)
						else UDim.new(0, offset4),
				}),
				TopBarLeftContainer = FFlagAddTraversalBackButton and (if enabled then React.createElement(
					View,
					{ tag = "row auto-xy" },
					{
						PaddedControlRow = React.createElement(
							View,
							{ tag = "row gap-xsmall auto-xy", LayoutOrder = 1 },
							{
								TraversalBackButton = if FFlagAddTraversalBackButton and (not isInExperienceUIVREnabled or not isSpatial())
									then React.createElement(TraversalBackButton)
									else nil,

								UnibarFrame = self:renderUnibarFrame(enabled3, eligible),
							}
						),
						ShopIcon = React.createElement(ShopIcon, {
							layoutOrder = 2,
							buttonSize = Constants2.TopBarButtonHeight * self.state.UiScale,
							leftGap = leftGap,
							onAreaChanged = if FFlagTopBarSignalizeKeepOutAreas
								then self.keepOutAreasStore.setKeepOutArea
								else self.props.setKeepOutArea,
						}),
						AgeRating = ageRating,
						RestyleTimer = if FFlagEnableRestyleTopBar and FFlagUseUIOverlayForCloudPlay
							then React.createElement(View, {
								tag = "auto-xy",
								LayoutOrder = 4,
								padding = { left = UDim.new(0, leftGap) },
							}, {
								Timer = React.createElement(RestyleTimer, {
									buttonSize = Constants2.TopBarButtonHeight * self.state.UiScale,
									followsUILessMode = true,
									onAreaChanged = if FFlagTopBarSignalizeKeepOutAreas
										then self.keepOutAreasStore.setKeepOutArea
										else self.props.setKeepOutArea,
									onAreaRemoved = if FFlagTopBarSignalizeKeepOutAreas
										then self.keepOutAreasStore.removeKeepOutArea
										else self.props.removeKeepOutArea,
								}),
							})
							else nil,
					}
				) else React.createElement(View, {
					tag = "row gap-xsmall auto-xy",
					onAbsoluteSizeChanged =
						if fFlagExperienceAgeRatingBadge then self.onAgeRatingControlsSizeChanged else nil,
				}, {
					TraversalBackButton = if FFlagAddTraversalBackButton and (not isInExperienceUIVREnabled or not isSpatial())
						then React.createElement(TraversalBackButton)
						else nil,

					UnibarFrame = self:renderUnibarFrame(enabled3, eligible),
				})),

				Unibar = if not FFlagAddTraversalBackButton then self:renderUnibarFrame(enabled3, eligible) else nil,

				HealthBar = if enabled2 then Roact.createElement(HealthBar, {}) else nil,

				AssistantBuildPillMenu = if FFlagAppNavMyStatsTab and canShowAssistantBuild() -- inferred equivalent call
					then React.createElement(BuildPillMenuPortalHost, {
						position = UDim2.new(1, 0, 0, 0),
						anchorPoint = Vector2.new(1, 0),
					})
					else nil,

				StackedElements = Roact.createElement("Frame", {
					BackgroundTransparency = 1,
					Position = if eligible and not enabled
						then Roact.joinBindings({
							width = self.ageRatingControlsWidth,
							visible = self.ageRatingControlsVisible,
						}):map(function(value)
							return UDim2.fromOffset(
								if FFlagAddTraversalBackButton or value.visible then value.width else 0,
								0
							)
						end)
						else self.unibarRightSidePosition,
					Size = UDim2.new(1, 0, 1, 0),
				}, {
					Padding = Roact.createElement("UIPadding", {
						PaddingLeft = if eligible and not enabled
							then Roact.joinBindings({
								visible = self.ageRatingControlsVisible,
								width = self.ageRatingControlsWidth,
							}):map(function(value): UDim
								local visible = value.visible or FFlagAddTraversalBackButton and value.width > 0
								return UDim.new(0, if visible then offset else 0)
							end)
							else UDim.new(0, offset),
					}),
					Layout = Roact.createElement("UIListLayout", {
						Padding = UDim.new(0, leftGap),
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Left,
						VerticalAlignment = Enum.VerticalAlignment.Top,
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),

					ShopGlobalIcon = if not enabled and v and self.state.shopGlobalIconEnabled
						then Roact.createElement(ShopGlobalIcon, {
							buttonSize = Constants2.TopBarButtonHeight * self.state.UiScale,
							layoutOrder = 1,
							leftGap = leftGap,
							showStatusIndicator = self.state.shopGlobalStatusIndicatorEnabled,
							onActivated = self.onShopGlobalIconActivated,
							onAreaChanged = if FFlagTopBarSignalizeKeepOutAreas
								then self.keepOutAreasStore.setKeepOutArea
								else self.props.setKeepOutArea,
							isActive = self.state.shopGlobalIconIsActive,
							icon = if not FFlagExperienceShopNewIconography and CommonIcon and self.shopIsActiveMappedSignal
								then CommonIcon("BuildingStore", nil, self.shopIsActiveMappedSignal)
								else nil,
						})
						else nil,

					AgeRating = if not enabled then ageRating else nil,

					RestyleTimer = if FFlagEnableRestyleTopBar and FFlagUseUIOverlayForCloudPlay and not enabled
						then React.createElement(View, {
							tag = "auto-xy",
							LayoutOrder = 4,
							padding = { left = UDim.new(0, leftGap) },
						}, {
							Timer = React.createElement(RestyleTimer, {
								buttonSize = Constants2.TopBarButtonHeight * self.state.UiScale,
								followsUILessMode = true,
								layoutOrder = 4,
								onAreaChanged = if FFlagTopBarSignalizeKeepOutAreas
									then self.keepOutAreasStore.setKeepOutArea
									else self.props.setKeepOutArea,
								onAreaRemoved = if FFlagTopBarSignalizeKeepOutAreas
									then self.keepOutAreasStore.removeKeepOutArea
									else self.props.removeKeepOutArea,
							}),
						})
						else nil,

					HealthBar = if enabled2 then nil else Roact.createElement(HealthBar, { layoutOrder = 10 }),
				}),
			}
		) or nil,

		FreeTrialChipHost = if FFlagEnableFreeTrialTopBarChip
			then React.createElement(FreeTrialChipHost, {
				position = UDim2.new(1, -xOffset, 0, yOffset2),
				size = UDim2.new(0.5, -xOffset, 0, Constants2.TopBarButtonHeight * self.state.UiScale),
				zIndex = 2,
				visible = visible,
			})
			else nil,

		UnibarRightFrame = Unibar
			and horizontalAlignment == Enum.HorizontalAlignment.Right
			and Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, yOffset3),
				Position = udim_4,
				AnchorPoint = Vector2.new(1, 0),
			}, {
				ChromeAnalytics = if Analytics then Roact.createElement(Analytics) else nil,
				Padding = Roact.createElement("UIPadding", {
					PaddingTop = UDim.new(0, offset2),
					PaddingBottom = UDim.new(0, offset3),
				}),
				Layout = Roact.createElement("UIListLayout", {
					Padding = UDim.new(0, leftGap),
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Right,
					VerticalAlignment = Enum.VerticalAlignment.Top,
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),

				HealthBar = Roact.createElement(HealthBar, { layoutOrder = 1 }),

				Unibar = Roact.createElement(Unibar, {
					onAreaChanged = if FFlagTopBarSignalizeKeepOutAreas
						then self.keepOutAreasStore.setKeepOutArea
						else self.props.setKeepOutArea,
					layoutOrder = 2,
				}),
			})
			or nil,

		TopBarFrame = Roact.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, yOffset3),
			Visible = v4,
			Position = udim,
		}, {
			LeftFrame = (enabled3 or not TenFootInterface:IsEnabled() or FFlagResponsiveUnitsDeprecateTenFoot)
				and Roact.createElement("Frame", {
					BackgroundTransparency = 1,
					Size = UDim2.new(0.5, -xOffset, 1, 0),
					Position = udim_2,
				}, {
					Layout = Roact.createElement("UIListLayout", {
						Padding = UDim.new(0, leftGap),
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Left,
						VerticalAlignment = Enum.VerticalAlignment.Top,
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),

					Blank = enabled3 and Roact.createElement("Frame", {
						LayoutOrder = 1,
						Size = UDim2.new(0, xOffset2, 0, 1),
						BackgroundTransparency = 1,
					}),

					MenuIcon = not isNewTiltIconEnabled() and Roact.createElement(MenuIcon, {
						layoutOrder = 1,
						showBadgeOver12 = self.props.showGameAgeRating and not eligible,
						onAreaChanged =
							if FFlagTopBarSignalizeKeepOutAreas then self.keepOutAreasStore.setKeepOutArea else nil,
					}),

					ChatIcon = not enabled3 and Roact.createElement(ChatIcon, { layoutOrder = 3 }) or nil,
				}),

			RightFrame = not Unibar and Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(0.5, -xOffset, 1, 0),
				Position = udim_3,
				AnchorPoint = Vector2.new(1, 0),
			}, {
				Layout = Roact.createElement("UIListLayout", {
					Padding = UDim.new(0, leftGap),
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Right,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),

				HealthBar = Roact.createElement(HealthBar, { layoutOrder = 1 }),

				MoreMenu = not TenFootInterface:IsEnabled() and Roact.createElement(MoreMenu, {
					layoutOrder = 2,
				}),
			}) or nil,
		}),
	})
end

local function mapStateToProps(props)
	if FFlagTopBarSignalizeMenuOpen then
		return nil
	end

	local inspectMenuOpen = props.displayOptions.inspectMenuOpen

	return {
		menuOpen = props.displayOptions.menuOpen,
		inspectMenuOpen = inspectMenuOpen,
	}
end

local result = UniversalAppPolicy.UniversalAppPolicy.connect(function(p, _)
	return { showGameAgeRating = p.getShowGameAgeRating() }
end)(TopBarApp)

local function mapDispatchToProps(callback)
	return {
		setScreenSize = if FFlagTopBarSignalizeScreenSize
			then nil
			else function(p)
				return callback(SetScreenSize(p))
			end,
		setKeepOutArea = if FFlagTopBarSignalizeKeepOutAreas
			then nil
			else function(p, p2, p3)
				return callback(SetKeepOutArea(p, p2, p3))
			end,
		removeKeepOutArea = if FFlagTopBarSignalizeKeepOutAreas
			then nil
			else function(p)
				return callback(RemoveKeepOutArea(p))
			end,
	}
end

return RoactRodux.UNSTABLE_connect2(if FFlagTopBarSignalizeMenuOpen then nil else mapStateToProps, mapDispatchToProps)(
	result
)