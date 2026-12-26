local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")
local StarterGui = game:GetService("StarterGui")
local Players = game:GetService("Players")
local RobloxReplicatedStorage = game:GetService("RobloxReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local UserGameSettings = UserSettings():GetService("UserGameSettings")

local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local Utility = require(RobloxGui.Modules.Settings.Utility)
local CachedPolicyService = require(CorePackages.Workspace.Packages.CachedPolicyService)

local Roact = require(CorePackages.Packages.Roact)
local Rodux = require(CorePackages.Packages.Rodux)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local UIBlox = require(CorePackages.Packages.UIBlox)
local Foundation = require(CorePackages.Packages.Foundation)
local FoundationProvider = Foundation.FoundationProvider
local ColorMode = Foundation.Enums.ColorMode
local React = require(CorePackages.Packages.React)
local ReactUtils = require(CorePackages.Packages.ReactUtils)
local useEventConnection = ReactUtils.useEventConnection
local Constants = UIBlox.App.Style.Constants
local ApolloClient = require(CoreGui.RobloxGui.Modules.ApolloClient)
local ApolloClient2 = require(CorePackages.Packages.ApolloClient)
local ApolloProvider = ApolloClient2.ApolloProvider
local parent = script.Parent
local Signals = require(CorePackages.Packages.Signals)
local InExperienceTopBar = require(CorePackages.Workspace.Packages.InExperienceTopBar)

local Reducer = require(parent.Reducers.Reducer)
local GlobalConfig = require(parent.GlobalConfig)
local PlayerListSwitcher = require(parent.PlayerListSwitcher)
local MakePlayerInfoRequests = require(parent.Thunks.MakePlayerInfoRequests)

local PlayerList = require(CorePackages.Workspace.Packages.PlayerList)
local PlatformLeaderboardsClient = require(CorePackages.Workspace.Packages.PlatformLeaderboardsClient)
local PlayerIconInfoStore = require(CorePackages.Workspace.Packages.PlayerIconInfoStore)
local BlockingUtility = require(CorePackages.Workspace.Packages.BlockingUtility)
local constants = PlayerList.Common.Constants
local PlayerRelationshipStore = PlayerList.PlayerRelationshipStore
local PlayerListPanel = PlayerList.Presentation.PlayerListPanel
local PlayerContextualMenuView = PlayerList.Presentation.PlayerContextualMenuView
local LeaderboardScrim = PlayerList.Presentation.LeaderboardScrim

local SetPlayerListEnabled = require(parent.Actions.SetPlayerListEnabled)
local SetPlayerListVisibility = require(parent.Actions.SetPlayerListVisibility)
local SetTempHideKey = require(parent.Actions.SetTempHideKey)
local SetTenFootInterface = require(parent.Actions.SetTenFootInterface)
local SetSmallTouchDevice = require(parent.Actions.SetSmallTouchDevice)
local SetIsUsingGamepad = require(parent.Actions.SetIsUsingGamepad)
local SetMinimized = require(parent.Actions.SetMinimized)
local SetSubjectToChinaPolicies = require(parent.Actions.SetSubjectToChinaPolicies)
local SetSettings = require(parent.Actions.SetSettings)

if not Players.LocalPlayer then
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
end

local FStringPlayerListOverrideType = require(parent.Flags.FStringPlayerListOverrideType)

local FFlagReplacePlayerIconRoduxWithSignal = require(CorePackages.Workspace.Packages.SharedFlags).FFlagReplacePlayerIconRoduxWithSignal

local FFlagBadgeVisibilitySettingEnabled = require(CorePackages.Workspace.Packages.SharedFlags).FFlagBadgeVisibilitySettingEnabled

local FFlagLuaSupportMicroGamepadPreferredInput = require(CorePackages.Workspace.Packages.SharedFlags).FFlagLuaSupportMicroGamepadPreferredInput
local FFlagEnableMobilePlayerListOnGamepad = PlayerList.Flags.FFlagEnableMobilePlayerListOnGamepad
local isReskinConsoleMobileRoute = PlayerList.Common.isReskinConsoleMobileRoute

local FFlagPlatformLeaderboardPersistStoreOnRemount = require(CorePackages.Workspace.Packages.SharedFlags).FFlagPlatformLeaderboardPersistStoreOnRemount

local FFlagPlayerListReskin = PlayerList.Flags.FFlagPlayerListReskin
local FFlagPlayerListContrastingTeamText = PlayerList.Flags.FFlagPlayerListContrastingTeamText
local FFlagPlayerListPersistVisibility = require(parent.Flags.FFlagPlayerListPersistVisibility)

local PlayerListContainer = PlayerList.Container.PlayerListContainer
local LeaderboardStoreInstanceManager = PlayerList.LeaderboardStoreInstanceManager
local PlayerListVisibilityStore = PlayerList.PlayerListVisibilityStore
local PlayerContextualMenuStore = PlayerList.PlayerContextualMenuStore
local playerIconInfoStore = PlayerIconInfoStore.PlayerIconInfoStore

local FFlagTopBarSignalizeSetCores = InExperienceTopBar.Flags.FFlagTopBarSignalizeSetCores

local function isUnderTestEZ(): boolean -- 1 equivalent call inferred from this helper
	return _G.__TESTEZ_RUNNING_TEST__ == true
end

local function isTouchOrGamepadInput(preferredInput) -- 2 equivalent calls inferred from this helper
	return preferredInput == Enum.PreferredInput.Touch
		or preferredInput == Enum.PreferredInput.Gamepad
		or FFlagLuaSupportMicroGamepadPreferredInput and preferredInput == Enum.PreferredInput.MicroGamepad
end

local function isCurrentReskinConsoleMobileRoute(preferredInput) -- 1 equivalent call inferred from this helper
	return isReskinConsoleMobileRoute({
		displaySize = GuiService.ViewportDisplaySize,
		preferredInput = preferredInput,
	})
end

local function isLargeConsoleLayout(preferredInput) -- 3 equivalent calls inferred from this helper
	return isCurrentReskinConsoleMobileRoute(preferredInput) -- inferred equivalent call
		or GuiService.ViewportDisplaySize == Enum.DisplaySize.Large and isTouchOrGamepadInput(preferredInput) -- inferred equivalent call
end

local function isSmallTouchScreen(preferredInput) -- 4 equivalent calls inferred from this helper
	local isSmall = GuiService.ViewportDisplaySize == Enum.DisplaySize.Small
	return Utility:IsSmallTouchScreen()
		or isLargeConsoleLayout(preferredInput) -- inferred equivalent call
		or isSmall and isTouchOrGamepadInput(preferredInput) -- inferred equivalent call
		or FStringPlayerListOverrideType == "mobile"
end

local function setupSettings(store)
	local function updateSettings() -- 3 equivalent calls inferred from this helper
		store:dispatch(SetSettings({
			reducedMotion = UserGameSettings.ReducedMotion,
			preferredTransparency = UserGameSettings.PreferredTransparency,
		}))
	end

	updateSettings() -- inferred equivalent call

	UserGameSettings:GetPropertyChangedSignal("PreferredTransparency"):Connect(function()
		updateSettings() -- inferred equivalent call
	end)
	UserGameSettings:GetPropertyChangedSignal("ReducedMotion"):Connect(function()
		updateSettings() -- inferred equivalent call
	end)
end

local PlayerListController = {}
PlayerListController.__index = PlayerListController

function PlayerListController.new()
	local self = setmetatable({}, PlayerListController)

	if FFlagPlayerListReskin then
		return self:_setupReskin()
	end

	if GlobalConfig.propValidation then
		Roact.setGlobalConfig({ propValidation = true })
	end

	if GlobalConfig.elementTracing then
		Roact.setGlobalConfig({ elementTracing = true })
	end

	self.layerCollectorRef = Roact.createRef()

	self.store = Rodux.Store.new(Reducer, nil, { Rodux.thunkMiddleware })

	setupSettings(self.store)

	if not StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.PlayerList) then
		self.store:dispatch(SetPlayerListEnabled(false))
	end

	coroutine.wrap(function()
		self.store:dispatch(SetSmallTouchDevice(isSmallTouchScreen(UserInputService.PreferredInput))) -- inferred equivalent call
	end)()

	self.store:dispatch(SetTenFootInterface(false))

	coroutine.wrap(function()
		self.store:dispatch(SetSubjectToChinaPolicies(CachedPolicyService:IsSubjectToChinaPolicies()))
	end)()

	self:_trackEnabled()

	local appStyleForUiModeStyleProvider = {
		themeName = ColorMode.Dark,
		fontName = Constants.FontName.Gotham,
	}

	self.root = Roact.createElement(RoactRodux.StoreProvider, { store = self.store }, {
		Switcher = Roact.createElement(PlayerListSwitcher, {
			appStyleForUiModeStyleProvider = appStyleForUiModeStyleProvider,
			setLayerCollectorEnabled = function(enabled)
				if not self.layerCollectorRef.current then
					return
				end
				self.layerCollectorRef.current.Enabled = enabled
			end,
		}),
	})

	self.root = Roact.createElement(ApolloProvider, { client = ApolloClient }, {
		StoreProvider = self.root,
	})
	function self._setIsUsingGamepad()
		local lastInputType = UserInputService:GetLastInputType()
		local v = lastInputType and lastInputType.Name:find("Gamepad")
		self.store:dispatch(SetIsUsingGamepad(v ~= nil))
	end

	function self._mountLeaderboardStore()
		LeaderboardStoreInstanceManager.createLeaderboardStoreInstance()
	end

	function self._unmountLeaderboardStore()
		LeaderboardStoreInstanceManager.cleanUpInstance()
	end

	if FFlagReplacePlayerIconRoduxWithSignal then
		self._unmountPlayerIconInfoStore = function()
			playerIconInfoStore.cleanUp()
		end
	else
		self._unmountPlayerIconInfoStore = nil
	end

	self._mountLeaderboardStore()
	self._setIsUsingGamepad()
	self.root = Roact.createElement(PlayerListContainer, {
		leaderboardStore = LeaderboardStoreInstanceManager.getLeaderboardStoreInstance,
		TopBarConstants = require(RobloxGui.Modules.TopBar.Constants),
	}, { PlayerListRoot = self.root })

	self.root = Roact.createElement("ScreenGui", {
		AutoLocalize = false,
		IgnoreGuiInset = true,
		DisplayOrder = 1,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		[Roact.Ref] = self.layerCollectorRef,
	}, { PlayerListRoot = self.root })

	self.element = Roact.mount(self.root, CoreGui, "PlayerList")

	self.topBarEnabled = true
	self.mounted = true
	self.coreGuiEnabled = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.PlayerList)
	self:_updateMounted()

	self.SetVisibleChangedEvent = Instance.new("BindableEvent")
	self.VisibilityChangedEvent = Instance.new("BindableEvent")

	if FFlagTopBarSignalizeSetCores then
		self.disposeEffect = Signals.createEffect(function(p)
			local getTopBarStore = InExperienceTopBar.Stores.GetTopBarStore
			if getTopBarStore then
				self:SetTopBarEnabled(getTopBarStore(p).getTopBarCoreGuiEnabled(p))
			end
		end)
	end

	self.store.changed:connect(function(p, p2)
		if p.displayOptions.setVisible ~= p2.displayOptions.setVisible then
			self.SetVisibleChangedEvent:Fire(p.displayOptions.setVisible)
		end
		if p.displayOptions.isVisible ~= p2.displayOptions.isVisible then
			self.VisibilityChangedEvent:Fire(p.displayOptions.isVisible)
		end
	end)

	return self
end

function PlayerListController:_updateMounted()
	local topBarEnabled = self.coreGuiEnabled and self.topBarEnabled
	if topBarEnabled and not self.mounted then
		self._mountLeaderboardStore()
		self._setIsUsingGamepad()
		self.element = Roact.mount(self.root, CoreGui, "PlayerList")
		self.mounted = true
	elseif not topBarEnabled and self.mounted then
		Roact.unmount(self.element)
		self._unmountLeaderboardStore()
		if self._unmountPlayerIconInfoStore then
			self._unmountPlayerIconInfoStore()
		end
		self.mounted = false
		if self.inspector then
			self.inspector:destroy()
			self.inspector = nil
		end
	end
end

function PlayerListController:_trackEnabled()
	StarterGui.CoreGuiChangedSignal:Connect(function(coreGuiType, coreGuiEnabled)
		if coreGuiType == Enum.CoreGuiType.All or coreGuiType == Enum.CoreGuiType.PlayerList then
			self.coreGuiEnabled = coreGuiEnabled
			self:_updateMounted()
			self.store:dispatch(SetPlayerListEnabled(coreGuiEnabled))
			if not coreGuiEnabled then
				GuiService:SetMenuIsOpen(false, constants.PLAYER_LIST_MENU)
			end
		end
	end)
end

function PlayerListController:GetIsModal()
	if FFlagPlayerListReskin then
		return isSmallTouchScreen(UserInputService.PreferredInput) -- inferred equivalent call
	end
	return self.store:getState().displayOptions.isSmallTouchDevice
end

local preferredTransparency = UserGameSettings:GetPropertyChangedSignal("PreferredTransparency")
local function ReskinElement(props)
	assert(
		FFlagPlayerListContrastingTeamText,
		"ReskinElement is only supported when FFlagPlayerListContrastingTeamText is on"
	)

	local preferredTransparency2, setPreferredTransparency = React.useState(UserGameSettings.PreferredTransparency)
	useEventConnection(preferredTransparency, function()
		setPreferredTransparency(UserGameSettings.PreferredTransparency)
	end, { preferredTransparency })

	local children = {
		Scrim = React.createElement(LeaderboardScrim, {
			isSmallTouchDevice = props.isSmallTouchDevice,
		}),

		Container = React.createElement(Foundation.View, props.resolveContainerProps(), {
			ReskinContainer = React.createElement(PlayerListContainer, {
				leaderboardStore = LeaderboardStoreInstanceManager.getLeaderboardStoreInstance,
				TopBarConstants = props.TopBarConstants,
			}, {
				PlayerListPanel = React.createElement(PlayerListPanel, {
					isSmallTouchDevice = props.isSmallTouchDevice,
					title = props.leaderboardTitle,
				}),
			}),
		}),

		ContextMenu = React.createElement(PlayerContextualMenuView, {
			isSmallTouchDevice = props.isSmallTouchDevice,
		}),
	}

	return React.createElement(FoundationProvider, {
		colorMode = ColorMode.Dark,
		device = props.foundationDevice,
		preferences = { preferredTransparency = preferredTransparency2 },
	}, children)
end

local function createReskinElement(props) -- 1 equivalent call inferred from this helper
	return React.createElement(ReskinElement, props)
end

function PlayerListController:_setupReskin()
	local React = require(CorePackages.Packages.React)
	local ReactRoblox = require(CorePackages.Packages.ReactRoblox)
	local Constants = require(RobloxGui.Modules.TopBar.Constants)
	local Foundation = require(CorePackages.Packages.Foundation)
	local foundationProvider = Foundation.FoundationProvider
	local colorMode = Foundation.Enums.ColorMode
	local device = Foundation.Enums.Device
	local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)
	local ContextMenuController = require(parent.ContextMenuController)

	local function translate(p, p2) -- 1 equivalent call inferred from this helper
		local success, result = pcall(function()
			return RobloxTranslator:FormatByKey(p)
		end)
		if success and result and result ~= "" then
			return result
		end
		return p2
	end

	local translated = translate("InGame.PlayerList.Leaderboard", "Leaderboard") -- inferred equivalent call

	local preferredInput = UserInputService.PreferredInput
	local isSmallTouchDevice = isSmallTouchScreen(preferredInput) -- inferred equivalent call

	local v = if isLargeConsoleLayout(preferredInput) then device.Console else device.Unknown -- inferred equivalent call

	local function restoreVisibilityOnDismiss()
		if PlayerContextualMenuStore.takeSuppressNextDismissRestore() then
			return
		end
		PlayerListVisibilityStore.setVisible(true)
	end

	if isSmallTouchDevice then
		PlayerContextualMenuStore.setOnDismiss(restoreVisibilityOnDismiss)
	end

	PlayerContextualMenuStore.setContextMenuOpener(function(p, anchorPosition, p2, p3)
		task.spawn(function()
			local menuData = ContextMenuController.buildMenuData(
				p,
				PlayerContextualMenuStore.closeContextMenu,
				isSmallTouchDevice,
				p3
			)

			if p.Parent == nil then
				return
			end

			menuData.anchorPosition = anchorPosition
			PlayerContextualMenuStore.setMenuDataIfCurrent(menuData, p2)
		end)
	end)

	local PlayerListInitialVisibleState = require(parent.PlayerListInitialVisibleState)
	PlayerListVisibilityStore.reset()
	if FFlagPlatformLeaderboardPersistStoreOnRemount then
		PlatformLeaderboardsClient.reset()
	end
	local function setStorePersistVisibility() -- 3 equivalent calls inferred from this helper
		PlayerListVisibilityStore.setShouldPersistVisibility(
			FFlagPlayerListPersistVisibility and not isSmallTouchDevice
		)
	end

	setStorePersistVisibility() -- inferred equivalent call

	PlayerListVisibilityStore.setVisible(PlayerListInitialVisibleState())

	self.SetVisibleChangedEvent = Instance.new("BindableEvent")
	self.VisibilityChangedEvent = Instance.new("BindableEvent")

	local function setupVisibilityEffect()
		local flag = false
		self._reskinSetVisibleEffect = Signals.createEffect(function(p)
			local visible = PlayerListVisibilityStore.getVisible(p)
			if flag then
				self.SetVisibleChangedEvent:Fire(visible)
			else
				flag = true
			end
		end)

		local flag2 = false
		self._reskinVisibilityEffect = Signals.createEffect(function(p)
			local effectiveVisible = PlayerListVisibilityStore.getEffectiveVisible(p)
			if flag2 then
				self.VisibilityChangedEvent:Fire(effectiveVisible)
			else
				flag2 = true
			end
		end)
	end

	local topBarHeight = Constants.TopBarHeight

	local function computeMobileTopInset(): number -- 1 equivalent call inferred from this helper
		local MOBILE_EDGE_GAP = constants.MOBILE_EDGE_GAP
		return math.max(MOBILE_EDGE_GAP, Constants.ApplyDisplayScale(MOBILE_EDGE_GAP))
	end
	local function computeMobilePosition(): UDim2
		return UDim2.new(0.5, 0, 0, topBarHeight + computeMobileTopInset()) -- inferred equivalent call
	end
	local binding, fn = React.createBinding(computeMobilePosition())
	local function resolveContainerProps()
		if isSmallTouchDevice then
			return {
				AnchorPoint = Vector2.new(0.5, 0),
				Position = binding,
				Size = UDim2.fromOffset(0, 0),
				tag = "auto-xy",
			}
		end
		local clamped = math.max(4, Constants.ApplyDisplayScale(4))
		return {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -clamped, 0, clamped + topBarHeight),
			Size = UDim2.fromOffset(0, 0),
			tag = "auto-xy",
		}
	end

	local function buildReskinElement()
		return React.createElement(foundationProvider, {
			colorMode = colorMode.Dark,
			device = v,
			preferences = { preferredTransparency = UserGameSettings.PreferredTransparency },
		}, {
			Scrim = React.createElement(LeaderboardScrim, {
				isSmallTouchDevice = isSmallTouchDevice,
			}),

			Container = React.createElement(Foundation.View, resolveContainerProps(), {
				ReskinContainer = React.createElement(PlayerListContainer, {
					leaderboardStore = LeaderboardStoreInstanceManager.getLeaderboardStoreInstance,
					TopBarConstants = Constants,
				}, {
					PlayerListPanel = React.createElement(PlayerListPanel, {
						isSmallTouchDevice = isSmallTouchDevice,
						title = translated,
					}),
				}),
			}),

			ContextMenu = React.createElement(PlayerContextualMenuView, {
				isSmallTouchDevice = isSmallTouchDevice,
			}),
		})
	end

	local function setupPlayerInfoRequests()
		local functions = {
			getState = function()
				return { players = Players:GetPlayers() }
			end,
			dispatch = function(self, data)
				if type(data) ~= "table" then
					return
				end
				if data.type == "SetPlayerIsBlocked" and data.userId then
					PlayerRelationshipStore.patchPlayerRelationship(data.userId, {
						isBlocked = data.isBlocked,
					})
				elseif data.type == "SetPlayerFriendStatus" and data.userId then
					PlayerRelationshipStore.patchPlayerRelationship(data.userId, {
						friendStatus = data.friendStatus,
					})
				end
			end,
		}
		local function request(player) -- 2 equivalent calls inferred from this helper
			MakePlayerInfoRequests(player)(functions)
		end
		for _, player in ipairs(Players:GetPlayers()) do
			request(player) -- inferred equivalent call
		end

		self._reskinPlayerAddedConn = Players.PlayerAdded:Connect(request)
		self._reskinPlayerRemovingConn = Players.PlayerRemoving:Connect(function(player)
			playerIconInfoStore.removePlayer(player.UserId)
			PlayerRelationshipStore.removePlayer(player.UserId)
		end)
		local function refreshOpenMenuForPlayer(player, friendStatus) -- 1 equivalent call inferred from this helper
			local menuData = PlayerContextualMenuStore.getMenuData(false)
			if menuData ~= nil and menuData.player == player then
				PlayerContextualMenuStore.openContextMenu(player, menuData.anchorPosition, friendStatus)
			end
		end

		self._reskinBlockedStatusConn = BlockingUtility:GetBlockedStatusChangedEvent()
			:Connect(function(p, isBlocked)
				local number = tonumber(p)
				if number then
					PlayerRelationshipStore.patchPlayerRelationship(number, { isBlocked = isBlocked })
				end
			end)
		self._reskinFriendStatusConn = Players.LocalPlayer.FriendStatusChanged:Connect(function(player, friendStatus)
			PlayerRelationshipStore.patchPlayerRelationship(player.UserId, {
				friendStatus = friendStatus,
			})
			refreshOpenMenuForPlayer(player, friendStatus) -- inferred equivalent call
		end)
		if FFlagBadgeVisibilitySettingEnabled then
			task.spawn(function()
				local sendPlayerProfileSettings = RobloxReplicatedStorage:WaitForChild(
					"SendPlayerProfileSettings",
					math.huge
				)
				self._reskinProfileSettingsConn = sendPlayerProfileSettings.OnClientEvent:Connect(function(p)
					local player = Players:GetPlayerByUserId(tonumber(p))
					if player then
						request(player) -- inferred equivalent call
					end
				end)
			end)
		end
	end

	local function teardownPlayerInfoRequests()
		if self._reskinPlayerAddedConn then
			self._reskinPlayerAddedConn:Disconnect()
			self._reskinPlayerAddedConn = nil
		end
		if self._reskinPlayerRemovingConn then
			self._reskinPlayerRemovingConn:Disconnect()
			self._reskinPlayerRemovingConn = nil
		end
		if self._reskinBlockedStatusConn then
			self._reskinBlockedStatusConn:Disconnect()
			self._reskinBlockedStatusConn = nil
		end
		if self._reskinFriendStatusConn then
			self._reskinFriendStatusConn:Disconnect()
			self._reskinFriendStatusConn = nil
		end
		if self._reskinProfileSettingsConn then
			self._reskinProfileSettingsConn:Disconnect()
			self._reskinProfileSettingsConn = nil
		end
		PlayerRelationshipStore.cleanUp()
	end

	local function mountReskin()
		setStorePersistVisibility() -- inferred equivalent call
		local playerListReskin = Instance.new("ScreenGui")
		playerListReskin.Name = "PlayerListReskin"
		playerListReskin.AutoLocalize = false
		playerListReskin.IgnoreGuiInset = true

		playerListReskin.DisplayOrder = if isUnderTestEZ() then -1 else 1 -- inferred equivalent call
		playerListReskin.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		playerListReskin.Parent = CoreGui
		local root = ReactRoblox.createRoot(playerListReskin)
		root:render(if FFlagPlayerListContrastingTeamText then createReskinElement({ -- inferred equivalent call
			isSmallTouchDevice = isSmallTouchDevice,
			foundationDevice = v,
			leaderboardTitle = translated,
			TopBarConstants = Constants,
			resolveContainerProps = resolveContainerProps,
		}) else buildReskinElement())
		self._reskinRoot = root
		self._reskinScreenGui = playerListReskin
		if isSmallTouchDevice then
			local function connectViewport(currentCamera)
				if self._reskinViewportConn then
					self._reskinViewportConn:Disconnect()
					self._reskinViewportConn = nil
				end
				if currentCamera then
					self._reskinViewportConn = currentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
						fn(computeMobilePosition())
					end)
					fn(computeMobilePosition())
				end
			end
			self._reskinCameraConn = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
				connectViewport(workspace.CurrentCamera)
			end)
			connectViewport(workspace.CurrentCamera)
		end
		setupPlayerInfoRequests()
	end

	local function unmountReskin()
		PlayerListVisibilityStore.setShouldPersistVisibility(false)
		teardownPlayerInfoRequests()
		if self._reskinCameraConn then
			self._reskinCameraConn:Disconnect()
			self._reskinCameraConn = nil
		end
		if self._reskinViewportConn then
			self._reskinViewportConn:Disconnect()
			self._reskinViewportConn = nil
		end
		if self._reskinRoot then
			self._reskinRoot:unmount()
			self._reskinRoot = nil
		end
		if self._reskinScreenGui then
			self._reskinScreenGui:Destroy()
			self._reskinScreenGui = nil
		end
		if self._reskinVisibilityEffect then
			self._reskinVisibilityEffect()
			self._reskinVisibilityEffect = nil
		end
		if self._reskinSetVisibleEffect then
			self._reskinSetVisibleEffect()
			self._reskinSetVisibleEffect = nil
		end
	end

	self.topBarEnabled = true
	self.coreGuiEnabled = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.PlayerList)

	self._reskin = {
		mountReskin = mountReskin,
		unmountReskin = unmountReskin,
		setupVisibilityEffect = setupVisibilityEffect,
	}

	if self.coreGuiEnabled then
		LeaderboardStoreInstanceManager.createLeaderboardStoreInstance()
		setupVisibilityEffect()
		mountReskin()
		self.mounted = true
	else
		self.mounted = false
	end

	if FFlagEnableMobilePlayerListOnGamepad then
		local function onPreferredInputChanged(preferredInput)
			local smallTouchScreen = isSmallTouchScreen(preferredInput) -- inferred equivalent call
			if smallTouchScreen == isSmallTouchDevice then
				return
			end
			if PlayerContextualMenuStore.getMenuData(false) ~= nil then
				PlayerContextualMenuStore.closeContextMenu()
			end
			isSmallTouchDevice = smallTouchScreen
			v = if isLargeConsoleLayout(preferredInput) then device.Console else device.Unknown -- inferred equivalent call
			PlayerContextualMenuStore.setOnDismiss(if isSmallTouchDevice then restoreVisibilityOnDismiss else nil)
			if self.mounted then
				unmountReskin()
				setupVisibilityEffect()
				mountReskin()
			end
			setStorePersistVisibility() -- inferred equivalent call

			local playerListInitialVisibleState = PlayerListInitialVisibleState(preferredInput)
			PlayerListVisibilityStore.setVisible(playerListInitialVisibleState)
			PlayerListVisibilityStore.setTempHideSnapshot(playerListInitialVisibleState)
		end

		self._onPreferredInputChanged = onPreferredInputChanged
		self._reskinPreferredInputConn = UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
			onPreferredInputChanged(UserInputService.PreferredInput)
		end)
	end

	self._reskinCoreGuiConn = StarterGui.CoreGuiChangedSignal:Connect(function(coreGuiType, coreGuiEnabled)
		if coreGuiType == Enum.CoreGuiType.All or coreGuiType == Enum.CoreGuiType.PlayerList then
			self.coreGuiEnabled = coreGuiEnabled
			self:SetTopBarEnabled(self.topBarEnabled)
		end
	end)

	ContextActionService:BindCoreAction(
		"RbxPlayerListToggle",
		function(_, userInputState, _)
			if not self.mounted then
				return Enum.ContextActionResult.Pass
			end
			if isSmallTouchDevice then
				return Enum.ContextActionResult.Pass
			end
			if GuiService.MenuIsOpen then
				return Enum.ContextActionResult.Pass
			end
			if userInputState ~= Enum.UserInputState.Begin then
				return Enum.ContextActionResult.Pass
			end
			self:SetVisibility(not self:GetVisibility())
			return Enum.ContextActionResult.Sink
		end,
		false,
		Enum.KeyCode.Tab
	)

	if FFlagTopBarSignalizeSetCores then
		self._reskinTopBarEffect = Signals.createEffect(function(p)
			local getTopBarStore = InExperienceTopBar.Stores.GetTopBarStore
			if getTopBarStore then
				self:SetTopBarEnabled(getTopBarStore(p).getTopBarCoreGuiEnabled(p))
			end
		end)
	end

	return self
end

function PlayerListController:GetVisibility()
	if FFlagPlayerListReskin then
		return PlayerListVisibilityStore.getEffectiveVisible(false)
	end
	return self.store:getState().displayOptions.isVisible
end

function PlayerListController:GetVisibilityChangedEvent()
	return self.VisibilityChangedEvent
end

function PlayerListController:GetSetVisible()
	if FFlagPlayerListReskin then
		return PlayerListVisibilityStore.getVisible(false)
	end
	return self.store:getState().displayOptions.setVisible
end

function PlayerListController:GetSetVisibleChangedEvent()
	return self.SetVisibleChangedEvent
end

function PlayerListController:SetVisibility(visible)
	if FFlagPlayerListReskin then
		if not visible then
			PlayerContextualMenuStore.closeContextMenu()
		end
		PlayerListVisibilityStore.setVisible(visible)
		return
	end
	self.store:dispatch(SetPlayerListVisibility(visible))
end

function PlayerListController:HideTemp(p, p2)
	if FFlagPlayerListReskin then
		if p2 and PlayerContextualMenuStore.getMenuData(false) ~= nil then
			PlayerContextualMenuStore.closeContextMenu()
		end

		PlayerListVisibilityStore.setTempHide(p, p2)
		return
	end
	if p2 == false then
		p2 = nil
	end
	self.store:dispatch(SetTempHideKey(p, p2))
end

function PlayerListController:SetTopBarEnabled(topBarEnabled)
	if FFlagPlayerListReskin then
		self.topBarEnabled = topBarEnabled
		local v = self.coreGuiEnabled and topBarEnabled
		if v and not self.mounted then
			LeaderboardStoreInstanceManager.createLeaderboardStoreInstance()
			self._reskin.setupVisibilityEffect()
			self._reskin.mountReskin()
			self.mounted = true
		elseif not v and self.mounted then
			self._reskin.unmountReskin()
			LeaderboardStoreInstanceManager.cleanUpInstance()
			self.mounted = false
		end
		return
	end
	self.topBarEnabled = topBarEnabled
	self:_updateMounted()
end

function PlayerListController:SetMinimized(minimized)
	if FFlagPlayerListReskin then
		return
	end
	self.store:dispatch(SetMinimized(minimized))
end

return PlayerListController