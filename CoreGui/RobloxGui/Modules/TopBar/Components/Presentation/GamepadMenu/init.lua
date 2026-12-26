local CorePackages = game:GetService("CorePackages")
local ContextActionService = game:GetService("ContextActionService")
local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")
local VRService = game:GetService("VRService")
local TextChatService = game:GetService("TextChatService")
local StarterGui = game:GetService("StarterGui")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local Cryo = require(CorePackages.Packages.Cryo)
local t = require(CorePackages.Packages.t)
local UIBlox = require(CorePackages.Packages.UIBlox)
local IXPServiceWrapper = require(CorePackages.Workspace.Packages.IxpServiceWrapper).IXPServiceWrapper
local AppUserLayers = require(CorePackages.Workspace.Packages.ExperimentLayers).AppUserLayers
local Signals = require(CorePackages.Packages.Signals)
local Display = require(CorePackages.Workspace.Packages.Display)

local withStyle = UIBlox.Core.Style.withStyle
local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local MenuHeader = require(script.MenuHeader)
local ChatIcon = require(script.ChatIcon)
local MenuCell = require(script.MenuCell)
local QuickMenuControllerBar = require(script.QuickMenuControllerBar)
local MenuNavigationToggleDialog = require(script.MenuNavigationToggleDialog)

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Modules = RobloxGui.Modules
local TopBar = Modules.TopBar
local TenFootInterface = require(Modules.TenFootInterface)
local FFlagEnableNewBackpack = require(CorePackages.Workspace.Packages.SharedFlags).FFlagEnableNewBackpack
local features = if FFlagEnableNewBackpack then require(CorePackages.Workspace.Packages.System).Features else nil
local BackpackScript = if not FFlagEnableNewBackpack then require(Modules.BackpackScript) else nil
local EmotesMenuMaster = require(Modules.EmotesMenu.EmotesMenuMaster)
local ChatSelector = require(Modules.ChatSelector)
local PlayerListManager = require(Modules.PlayerList.PlayerListManager)

local isNewInGameMenuEnabled = require(Modules.isNewInGameMenuEnabled)
local InGameMenuConstants = require(Modules.InGameMenuConstants)
local Enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled

local CoreGuiCommon = require(CorePackages.Workspace.Packages.CoreGuiCommon)
local FFlagTopBarSignalizeScreenSize = CoreGuiCommon.Flags.FFlagTopBarSignalizeScreenSize

local Telemetry = require(TopBar:WaitForChild("Telemetry"))
local LogGamepadOpenExperienceControlsMenu = Telemetry.LogGamepadOpenExperienceControlsMenu
local default = Telemetry.GamepadMenuTelemetry.default
local gameSettings = UserSettings().GameSettings
local parent = script.Parent.Parent
local actions = parent.Parent.Actions
local SetGamepadMenuOpen = require(actions.SetGamepadMenuOpen)
local EnumGamepadMenuOptions = require(script.EnumGamepadMenuOptions)

local iconslogoblock = Images["icons/logo/block"]
local iconsmenuAR = Images["icons/menu/AR"]

local iconsactionsrespawn = Images["icons/actions/respawn"]
local iconsnavigationclose = Images["icons/navigation/close"]

local component_assetscircle_17 = Images["component_assets/circle_17"]
local rect = Rect.new(8, 8, 9, 9)

local GamepadMenu = Roact.PureComponent:extend("GamepadMenu")
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagAddMenuNavigationToggleDialog = SharedFlags.FFlagAddMenuNavigationToggleDialog
local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls
local FFlagExperienceMenuGamepadExposureEnabled = SharedFlags.FFlagExperienceMenuGamepadExposureEnabled
local FFlagMountCoreGuiBackpack = require(Modules.Flags.FFlagMountCoreGuiBackpack)

local getFFlagExpChatAlwaysRunTCS = SharedFlags.getFFlagExpChatAlwaysRunTCS

local ToastNotification
local toastNotificationWrapper
local toast
task.spawn(function()
	ToastNotification = CoreGui:WaitForChild("ToastNotification", 3)
	if ToastNotification ~= nil then
		toastNotificationWrapper = ToastNotification:WaitForChild("ToastNotificationWrapper", 3)
	else
		toastNotificationWrapper = nil
	end
	toast = if toastNotificationWrapper ~= nil then toastNotificationWrapper:FindFirstChild("Toast", true) else nil
end)

GamepadMenu.validateProps = t.strictInterface({
	screenSize = if FFlagTopBarSignalizeScreenSize then nil else t.Vector2,

	chatVersion = t.optional(t.EnumItem),
	chatEnabled = t.boolean,
	leaderboardEnabled = t.boolean,
	emotesEnabled = t.boolean,
	backpackEnabled = if FFlagMountCoreGuiBackpack then nil else t.boolean,

	respawnEnabled = t.boolean,

	leaderboardOpen = t.boolean,
	backpackOpen = t.boolean,
	emotesOpen = t.boolean,

	menuOpen = t.boolean,
	topBarEnabled = if FFlagMountCoreGuiBackpack then t.boolean else nil,

	setGamepadMenuOpen = t.callback,
	isGamepadMenuOpen = t.boolean,
})

function GamepadMenu:init()
	if FFlagMountCoreGuiBackpack then
		self:setState({
			selectedIndex = 1,
			menuActions = {},
			mountBackpack = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Backpack),
		})

		StarterGui.CoreGuiChangedSignal:Connect(function(coreGuiType, mountBackpack: boolean)
			if coreGuiType == Enum.CoreGuiType.Backpack or coreGuiType == Enum.CoreGuiType.All then
				self:setState({ mountBackpack = mountBackpack })
			end
		end)
	else
		self:setState({
			selectedIndex = 1,
			menuActions = {},
		})
	end

	if FFlagExperienceMenuGamepadExposureEnabled then
		self.loggedExperienceMenuGamepadExposure = false
	end

	self.boundMenuOpenActions = false

	self.lastMenuButtonPress = 0

	function self.toggleChatVisibilityAction(_, userInputState, _)
		if userInputState == Enum.UserInputState.Begin then
			self.toggleChatVisible()
			default.onOptionSelected({
				menuOptionName = EnumGamepadMenuOptions.Chat,
				usedShortcut = true,
				isToggleOpen = ChatSelector:GetVisibility(),
			})
		end
	end

	function self.toggleMenuVisibleAction(_, userInputState, _)
		if self.props.menuOpen then
			return Enum.ContextActionResult.Pass
		end

		local visible = toast ~= nil and toast.Visible
		if userInputState == Enum.UserInputState.Begin then
			self.lastMenuButtonPress = tick()
			return Enum.ContextActionResult.Pass
		elseif userInputState == Enum.UserInputState.End and (not visible or tick() - self.lastMenuButtonPress < 1) then
			local gamepadMenuOpen = not self.props.isGamepadMenuOpen

			if gamepadMenuOpen and PlayerListManager:GetIsModal() and PlayerListManager:GetVisibility() then
				PlayerListManager:SetVisibility(false)
			end

			self.props.setGamepadMenuOpen(gamepadMenuOpen)
			LogGamepadOpenExperienceControlsMenu(gamepadMenuOpen)
			self:logExperienceMenuGamepadExposure()

			return Enum.ContextActionResult.Sink
		end

		return Enum.ContextActionResult.Pass
	end

	function self.closeMenuAction(_, userInputState, _)
		if userInputState ~= Enum.UserInputState.Begin then
			return Enum.ContextActionResult.Pass
		end

		self.props.setGamepadMenuOpen(false)

		return Enum.ContextActionResult.Sink
	end

	function self.leaveGameMenuAction(_, userInputState, _)
		if userInputState ~= Enum.UserInputState.Begin then
			return Enum.ContextActionResult.Pass
		end

		GamepadMenu.leaveGame()

		self.props.setGamepadMenuOpen(false)
		default.onOptionSelected({
			menuOptionName = EnumGamepadMenuOptions.Leave,
			usedShortcut = true,
			isToggleOpen = true,
		})

		return Enum.ContextActionResult.Sink
	end

	function self.respawnMenuAction(_, userInputState, _)
		if userInputState ~= Enum.UserInputState.Begin then
			return Enum.ContextActionResult.Pass
		end

		GamepadMenu.respawnCharacter()

		self.props.setGamepadMenuOpen(false)
		default.onOptionSelected({
			menuOptionName = EnumGamepadMenuOptions.Respawn,
			usedShortcut = true,
			isToggleOpen = true,
		})

		return Enum.ContextActionResult.Sink
	end

	self.lastThumbStickMove = 0

	function self.moveSelectionAction(_, userInputState, input)
		if userInputState == Enum.UserInputState.Begin then
			if input.KeyCode == Enum.KeyCode.DPadUp then
				if self.state.selectedIndex > 1 then
					self:setState({
						selectedIndex = self.state.selectedIndex - 1,
					})
				end
				return Enum.ContextActionResult.Sink
			elseif input.KeyCode == Enum.KeyCode.DPadDown then
				if self.state.selectedIndex < #self.state.menuActions then
					self:setState({
						selectedIndex = self.state.selectedIndex + 1,
					})
				end
				return Enum.ContextActionResult.Sink
			end
		elseif input.KeyCode == Enum.KeyCode.Thumbstick1 then
			if tick() - self.lastThumbStickMove < 0.15 then
				return Enum.ContextActionResult.Pass
			end
			if input.Position.Y > 0.8 then
				if self.state.selectedIndex > 1 then
					self:setState({
						selectedIndex = self.state.selectedIndex - 1,
					})
					self.lastThumbStickMove = tick()
				end
				return Enum.ContextActionResult.Pass
			elseif input.Position.Y < -0.8 then
				if self.state.selectedIndex < #self.state.menuActions then
					self:setState({
						selectedIndex = self.state.selectedIndex + 1,
					})
					self.lastThumbStickMove = tick()
				end
				return Enum.ContextActionResult.Sink
			end
		end
		return Enum.ContextActionResult.Pass
	end

	function self.goToTopAction(_, userInputState, _)
		if userInputState ~= Enum.UserInputState.Begin then
			return Enum.ContextActionResult.Pass
		end

		self:setState({ selectedIndex = 1 })
	end

	function self.goToBottomAction(_, userInputState, _)
		if userInputState ~= Enum.UserInputState.Begin then
			return Enum.ContextActionResult.Pass
		end

		self:setState({ selectedIndex = #self.state.menuActions })
	end

	function self.activateSelectionAction(_, userInputState, _)
		if userInputState ~= Enum.UserInputState.Begin then
			return Enum.ContextActionResult.Pass
		end

		local menuAction = self.state.menuActions[self.state.selectedIndex]
		self.props.setGamepadMenuOpen(false)

		GuiService:SetMenuIsOpen(false, "GamepadMenu")

		menuAction.onActivated()
		local function isMenuOptionToggleOpenOnSelect(name) -- 1 equivalent call inferred from this helper
			if name == EnumGamepadMenuOptions.Leaderboard then
				return PlayerListManager:GetSetVisible()
			end

			return true
		end

		default.onOptionSelected({
			menuOptionName = menuAction.name,
			usedShortcut = false,
			isToggleOpen = isMenuOptionToggleOpenOnSelect(menuAction.name), -- inferred equivalent call
		})

		return Enum.ContextActionResult.Sink
	end

	function self.overlayDismiss()
		self.props.setGamepadMenuOpen(false)
	end

	if FFlagTopBarSignalizeScreenSize then
		local getViewportSize = Display.GetDisplayStore(false).getViewportSize

		self.disposeScreenSize = Signals.createEffect(function(p)
			self:setState({ screenSize = getViewportSize(p) })
		end)
	end
end

function GamepadMenu.openRootMenu()
	if isNewInGameMenuEnabled() then
		local InGameMenuInit = require(Modules.InGameMenuInit)
		InGameMenuInit.openInGameMenu(InGameMenuConstants.MainPagePageKey)
	else
		local SettingsHub = require(Modules.Settings.SettingsHub)
		SettingsHub:SetVisibility(true, nil, nil, true, InGameMenuConstants.AnalyticsMenuOpenTypes.PlayersTriggered)
	end
end

function GamepadMenu.openUnibarMenu()
	local Service = require(Modules.Chrome.Service)
	Service:enableFocusNav()
end

function GamepadMenu.closeUnibarMenu()
	local Service = require(Modules.Chrome.Service)
	Service:disableFocusNav()
end

function GamepadMenu.toggleChatVisible()
	ChatSelector:ToggleVisibility()
	gameSettings.ChatVisible = ChatSelector:GetVisibility()
end

function GamepadMenu.focusChatBar()
	ChatSelector:SetVisible(true)
	gameSettings.ChatVisible = true
	ChatSelector:FocusChatBar()
end

function GamepadMenu.toggleLeaderboard()
	if isNewInGameMenuEnabled() then
		local InGameMenuInit = require(Modules.InGameMenuInit)
		InGameMenuInit.openPlayersPage()
	else
		PlayerListManager:SetVisibility(not PlayerListManager:GetSetVisible())
	end
end

function GamepadMenu.toggleEmotesMenu()
	if EmotesMenuMaster:isOpen() then
		EmotesMenuMaster:close()
	else
		EmotesMenuMaster:open()
	end
end

function GamepadMenu.toggleBackpack()
	if FFlagEnableNewBackpack then
		features.toggleVisibility(features.FeatureName.Backpack)
	else
		BackpackScript:OpenClose()
	end
end

function GamepadMenu.leaveGame()
	if isNewInGameMenuEnabled() then
		local InGameMenuInit = require(Modules.InGameMenuInit)
		InGameMenuInit.openGameLeavePage()
	else
		local SettingsHub = require(Modules.Settings.SettingsHub)
		SettingsHub:SetVisibility(
			true,
			false,
			SettingsHub.Instance.LeaveGamePage,
			true,
			InGameMenuConstants.AnalyticsMenuOpenTypes.GamepadLeaveGame
		)
	end
end

function GamepadMenu.respawnCharacter()
	if isNewInGameMenuEnabled() then
		local InGameMenuInit = require(Modules.InGameMenuInit)
		InGameMenuInit.openCharacterResetPage()
	else
		local SettingsHub = require(Modules.Settings.SettingsHub)
		SettingsHub:SetVisibility(
			true,
			false,
			SettingsHub.Instance.ResetCharacterPage,
			true,
			InGameMenuConstants.AnalyticsMenuOpenTypes.GamepadResetCharacter
		)
	end
end

function GamepadMenu.shouldShowChatMenuOption(chatVersion, chatEnabled)
	if not TenFootInterface:IsEnabled() then
		return chatEnabled
	end

	chatVersion = chatVersion or TextChatService.ChatVersion

	if getFFlagExpChatAlwaysRunTCS() then
		return chatEnabled
	end

	return chatEnabled and chatVersion == Enum.ChatVersion.TextChatService
end

function GamepadMenu:getMenuActionsFromProps(props)
	local menuActions = {}

	table.insert(menuActions, {
		name = EnumGamepadMenuOptions.Menu,
		icon = iconslogoblock,
		iconComponent = nil,
		localizationKey = "CoreScripts.TopBar.Menu",
		onActivated = GamepadMenu.openRootMenu,
	})

	if GamepadMenu.shouldShowChatMenuOption(self.chatVersion, self.chatEnabled) then
		table.insert(menuActions, {
			name = EnumGamepadMenuOptions.Chat,
			icon = nil,
			iconComponent = ChatIcon,
			localizationKey = "CoreScripts.TopBar.Chat",
			onActivated = GamepadMenu.focusChatBar,
		})
	end

	if Enabled() then
		table.insert(menuActions, {
			name = EnumGamepadMenuOptions.Unibar,
			icon = iconsmenuAR,
			iconComponent = nil,
			localizationKey = "CoreScripts.TopBar.Title.ExperienceControls",
			onActivated = GamepadMenu.openUnibarMenu,
		})
	end

	if self.leaderboardEnabled or TenFootInterface:IsEnabled() then
		local icon = self.leaderboardOpen and "rbxasset://textures/ui/TopBar/leaderboardOn.png"
			or "rbxasset://textures/ui/TopBar/leaderboardOff.png"

		table.insert(menuActions, {
			name = EnumGamepadMenuOptions.Leaderboard,
			icon = icon,
			iconComponent = nil,
			localizationKey = "CoreScripts.TopBar.Leaderboard",
			onActivated = GamepadMenu.toggleLeaderboard,
		})
	end

	if self.emotesEnabled then
		local icon = self.emotesOpen and "rbxasset://textures/ui/TopBar/emotesOn.png"
			or "rbxasset://textures/ui/TopBar/emotesOff.png"

		table.insert(menuActions, {
			name = EnumGamepadMenuOptions.Emotes,
			icon = icon,
			iconComponent = nil,
			localizationKey = "CoreScripts.TopBar.Emotes",
			onActivated = GamepadMenu.toggleEmotesMenu,
		})
	end

	local v
	if FFlagMountCoreGuiBackpack then
		v = self.topBarEnabled and props.mountBackpack
	else
		v = self.backpackEnabled
	end

	if v then
		local icon = self.backpackOpen and "rbxasset://textures/ui/TopBar/inventoryOn.png"
			or "rbxasset://textures/ui/TopBar/inventoryOff.png"

		table.insert(menuActions, {
			name = EnumGamepadMenuOptions.Inventory,
			icon = icon,
			iconComponent = nil,
			localizationKey = "CoreScripts.TopBar.Inventory",
			onActivated = GamepadMenu.toggleBackpack,
		})
	end

	if self.respawnEnabled then
		table.insert(menuActions, {
			name = EnumGamepadMenuOptions.Respawn,
			icon = iconsactionsrespawn,
			iconComponent = nil,
			localizationKey = "CoreScripts.TopBar.Respawn",
			onActivated = GamepadMenu.respawnCharacter,
		})
	end

	table.insert(menuActions, {
		name = EnumGamepadMenuOptions.Leave,
		icon = iconsnavigationclose,
		iconComponent = nil,
		localizationKey = "CoreScripts.TopBar.Leave",
		onActivated = GamepadMenu.leaveGame,
	})

	return menuActions
end

function GamepadMenu.getDerivedStateFromProps(data, p)
	local menuActions
	if FFlagMountCoreGuiBackpack then
		menuActions = GamepadMenu.getMenuActionsFromProps(data, p)
	else
		menuActions = GamepadMenu.getMenuActionsFromProps(data)
	end

	local selectedIndex = p.selectedIndex or 1
	if selectedIndex > #menuActions then
		selectedIndex = #menuActions
	end

	return Cryo.Dictionary.join(p, {
		selectedIndex = selectedIndex,
		menuActions = menuActions,
	})
end

function GamepadMenu:render()
	return withStyle(function(p)
		local theme = p.Theme

		local children = {}

		children.Layout = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			SortOrder = Enum.SortOrder.LayoutOrder,
		})

		children.MenuHeader = Roact.createElement(MenuHeader, {
			layoutOrder = 1,
			height = 120,
		})

		for selectedIndex, menuAction in ipairs(self.state.menuActions) do
			children[menuAction.name] = Roact.createElement(MenuCell, {
				layoutOrder = selectedIndex + 1,

				icon = menuAction.icon,
				iconComponent = menuAction.iconComponent,
				localizationKey = menuAction.localizationKey,
				height = 56,

				hasDivider = selectedIndex ~= #self.state.menuActions,
				isSelected = selectedIndex == self.state.selectedIndex,
			})
		end

		local yOffset = #self.state.menuActions * 56 + 120

		local scale = 1
		local screenSize = if FFlagTopBarSignalizeScreenSize then self.state.screenSize else self.props.screenSize

		if yOffset > screenSize.Y * 0.75 then
			scale = screenSize.Y * 0.75 / yOffset
		end

		if screenSize.X * 0.75 < 336 then
			local v = screenSize.X * 0.75 / 336
			if scale > v then
				scale = v
			end
		end

		if scale < 1 then
			children.UIScale = Roact.createElement("UIScale", { Scale = scale })
		end

		local isGamepadMenuOpen = self.props.isGamepadMenuOpen
		local controllerBar
		if isGamepadMenuOpen then
			controllerBar = Roact.createElement(QuickMenuControllerBar, {
				chatMenuEnabled = self.shouldShowChatMenuOption(self.props.chatVersion, self.props.chatEnabled),
			})
		end

		local children2 = {
			Menu = Roact.createElement(ImageSetLabel, {
				BackgroundTransparency = 1,
				Image = component_assetscircle_17,
				SliceCenter = rect,
				ScaleType = Enum.ScaleType.Slice,
				ImageTransparency = theme.BackgroundUIContrast.Transparency,
				ImageColor3 = theme.BackgroundUIContrast.Color,
				Size = UDim2.fromOffset(336, yOffset),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
			}, children),

			ControllerBar = controllerBar,
			MenuNavigationToggleDialog = if not Enabled() and not FFlagEnableConsoleExpControls and FFlagAddMenuNavigationToggleDialog
				then Roact.createElement(MenuNavigationToggleDialog, {
					Position = UDim2.fromScale(0.5, 0.1),
				})
				else nil,
		}

		return Roact.createElement("TextButton", {
			Visible = isGamepadMenuOpen,
			Text = "",
			BackgroundTransparency = theme.Overlay.Transparency,
			BackgroundColor3 = theme.Overlay.Color,
			Size = UDim2.fromScale(1, 1),
			BorderSizePixel = 0,
			ZIndex = 10,

			[Roact.Event.Activated] = self.overlayDismiss,
		}, children2)
	end)
end

function GamepadMenu:didMount()
	if not VRService.VREnabled then
		ContextActionService:BindCoreAction(
			"TopBarGamepadToggleGamepadMenu",
			self.toggleMenuVisibleAction,
			false,
			Enum.KeyCode.ButtonStart
		)
	end
end

function GamepadMenu:bindMenuOpenActions()
	self.boundMenuOpenActions = true

	ContextActionService:BindCoreAction(
		"TopBarGamepadFreezeController",
		function() end,
		false,
		Enum.UserInputType.Gamepad1
	)
	ContextActionService:BindCoreAction("TopBarGamepadCloseMenu", self.closeMenuAction, false, Enum.KeyCode.ButtonB)
	ContextActionService:BindCoreAction("TopBarGamepadLeaveGame", self.leaveGameMenuAction, false, Enum.KeyCode.ButtonX)
	ContextActionService:BindCoreAction(
		"TopBarGamepadRespawnAction",
		self.respawnMenuAction,
		false,
		Enum.KeyCode.ButtonY
	)
	ContextActionService:BindCoreAction(
		"TopBarGamepadActivateSelection",
		self.activateSelectionAction,
		false,
		Enum.KeyCode.ButtonA
	)
	ContextActionService:BindCoreAction(
		"TopBarGamepadMoveSelection",
		self.moveSelectionAction,
		false,
		Enum.KeyCode.Thumbstick1,
		Enum.KeyCode.DPadUp,
		Enum.KeyCode.DPadDown
	)

	ContextActionService:BindCoreAction(
		"TopBarGamepadMoveSelectionTop",
		self.goToTopAction,
		false,
		Enum.KeyCode.ButtonL2
	)
	ContextActionService:BindCoreAction(
		"TopBarGamepadMoveSelectionBottom",
		self.goToBottomAction,
		false,
		Enum.KeyCode.ButtonR2
	)

	ContextActionService:BindCoreAction(
		"TopBarGamepadToggleChatVisibility",
		self.toggleChatVisibilityAction,
		false,
		Enum.KeyCode.ButtonR1
	)

	ContextActionService:BindCoreAction(
		"TopBarGamepadToggleGamepadMenu",
		self.toggleMenuVisibleAction,
		false,
		Enum.KeyCode.ButtonStart
	)
end

function GamepadMenu:unbindMenuOpenActions()
	self.boundMenuOpenActions = false

	ContextActionService:UnbindCoreAction("TopBarGamepadFreezeController")
	ContextActionService:UnbindCoreAction("TopBarGamepadCloseMenu")
	ContextActionService:UnbindCoreAction("TopBarGamepadActivateSelection")
	ContextActionService:UnbindCoreAction("TopBarGamepadLeaveGame")
	ContextActionService:UnbindCoreAction("TopBarGamepadRespawnAction")
	ContextActionService:UnbindCoreAction("TopBarGamepadMoveSelection")
	ContextActionService:UnbindCoreAction("TopBarGamepadMoveSelectionTop")
	ContextActionService:UnbindCoreAction("TopBarGamepadMoveSelectionBottom")
	ContextActionService:UnbindCoreAction("TopBarGamepadToggleChatVisibility")
end

function GamepadMenu:unbindAllActions()
	if self.boundMenuOpenActions then
		self:unbindMenuOpenActions()
	end

	ContextActionService:UnbindCoreAction("TopBarGamepadToggleGamepadMenu")
end

function GamepadMenu:didUpdate(p, _)
	local flag = p.isGamepadMenuOpen ~= self.props.isGamepadMenuOpen
	local isGamepadMenuOpen = self.props.isGamepadMenuOpen

	if flag then
		if isGamepadMenuOpen then
			self:bindMenuOpenActions()

			if self.state.selectedIndex ~= 1 then
				self:setState({ selectedIndex = 1 })
			end

			self.savedSelectedCoreObject = GuiService.SelectedCoreObject
			GuiService.SelectedCoreObject = nil
			self.savedSelectedObject = GuiService.SelectedObject
			GuiService.SelectedObject = nil

			GuiService:SetMenuIsOpen(true, "GamepadMenu")

			if Enabled() then
				GamepadMenu.closeUnibarMenu()
			end
		else
			self:unbindMenuOpenActions()

			GuiService:SetMenuIsOpen(false, "GamepadMenu")
		end
	end
end

function GamepadMenu:willUnmount()
	self:unbindAllActions()

	if FFlagTopBarSignalizeScreenSize then
		self.disposeScreenSize()
	end
end

function GamepadMenu:logExperienceMenuGamepadExposure()
	if FFlagExperienceMenuGamepadExposureEnabled and not self.loggedExperienceMenuGamepadExposure then
		IXPServiceWrapper:LogFlagLinkedUserLayerExposure(AppUserLayers.ExperienceMenuGamepadExposureLayer)
		self.loggedExperienceMenuGamepadExposure = true
	end
end

local function mapStateToProps(data)
	local topbarEnabled = data.displayOptions.topbarEnabled

	return {
		screenSize = if FFlagTopBarSignalizeScreenSize then nil else data.displayOptions.screenSize,

		chatEnabled = data.coreGuiEnabled[Enum.CoreGuiType.Chat] and topbarEnabled and not VRService.VREnabled,
		leaderboardEnabled = data.coreGuiEnabled[Enum.CoreGuiType.PlayerList] and topbarEnabled,
		emotesEnabled = data.moreMenu.emotesEnabled
			and data.coreGuiEnabled[Enum.CoreGuiType.EmotesMenu]
			and topbarEnabled,

		backpackEnabled =
			if FFlagMountCoreGuiBackpack then nil else data.coreGuiEnabled[Enum.CoreGuiType.Backpack] and topbarEnabled,

		respawnEnabled = data.respawn.enabled,

		topBarEnabled = if FFlagMountCoreGuiBackpack then topbarEnabled else nil,
		leaderboardOpen = data.moreMenu.leaderboardOpen,
		backpackOpen = data.moreMenu.backpackOpen,
		emotesOpen = data.moreMenu.emotesOpen,

		menuOpen = data.displayOptions.menuOpen,

		isGamepadMenuOpen = data.displayOptions.isGamepadMenuOpen,
	}
end

local function mapDispatchToProps(callback)
	return {
		setGamepadMenuOpen = function(gamepadMenuOpen)
			return callback(SetGamepadMenuOpen(gamepadMenuOpen))
		end,
	}
end

return RoactRodux.UNSTABLE_connect2(mapStateToProps, mapDispatchToProps)(GamepadMenu)