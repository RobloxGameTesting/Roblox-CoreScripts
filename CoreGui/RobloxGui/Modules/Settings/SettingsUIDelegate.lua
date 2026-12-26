local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local CorePackages = game:GetService("CorePackages")
local Observable = require(CorePackages.Workspace.Packages.Observable)
local VrSpatialUi = require(CorePackages.Workspace.Packages.VrSpatialUi)
local PanelType = VrSpatialUi.Constants.PanelType
local UIManager = VrSpatialUi.UIManager
local Theme = require(script.Parent.Theme)
local Create = require(CorePackages.Workspace.Packages.AppCommonLib).Create
local inGameMenu = require(CorePackages.Workspace.Packages.CoreScriptsCommon).Constants.InGameMenu
local UIBlox = require(CorePackages.Packages.UIBlox)
local GetStyleTokens = require(RobloxGui.Modules.Chrome.ChromeShared.Utility.GetStyleTokens)

local ChatSelector = require(RobloxGui.Modules.ChatSelector)

local coreScriptVersionEnabled = game:GetEngineFeature("CoreScriptVersionEnabled")
local defineFastInt = game:DefineFastInt("SpatialUIDarkenBackgroundTransparency", 0)
local defineFastInt2 = game:DefineFastInt("SpatialUIVersionTextSizeScaled", 1400)

local InExperienceUIVRIXP = require(CorePackages.Workspace.Packages.SharedExperimentDefinition).InExperienceUIVRIXP
local FFlagSpatialUIFixMenuPanelChatExclusive = require(RobloxGui.Modules.Settings.Flags.FFlagSpatialUIFixMenuPanelChatExclusive)
local defineFastFlag = game:DefineFastFlag("SpatialUIFixGameInviteChatExclusive", false)

local v = {
	HUB_BAR_WIDTH = inGameMenu.HubBarWidth,
	ASPECT_RATIO = inGameMenu.HubBarWidth / inGameMenu.PageMaxHeight,
}

local styleTokens
local function fn() -- 1 equivalent call inferred from this helper
	if styleTokens == nil then
		styleTokens = GetStyleTokens()
	end
	return styleTokens
end

local function setFieldWithBackup(clippingShield, originalShieldConfig, key: string, p) -- 3 equivalent calls inferred from this helper
	if originalShieldConfig ~= nil then
		originalShieldConfig[key] = clippingShield[key]

		clippingShield[key] = p
	end
end

local function restoreFieldFromBackup(clippingShield, originalShieldConfig, key: string) -- 3 equivalent calls inferred from this helper
	if originalShieldConfig ~= nil then
		clippingShield[key] = originalShieldConfig[key]
	end
end

local SettingsUIDelegate = {}
SettingsUIDelegate.__index = SettingsUIDelegate

function SettingsUIDelegate.new(settingsHub)
	local self = {
		_settingsHub = settingsHub,
		_originalShieldConfig = nil,
		_backgroundUICorner = nil,
		_vrEnabled = false,
		_surfaceGuiEnabledConnection = nil,
		_topBarConnection = nil,
		_userGui = nil,
		_windowsVisibilityValues = {},
		_windowsDisconnectCallbacks = {},
		_openVRMenuHandler = nil,
		_originalVersionTextSizes = {},
	}
	setmetatable(self, SettingsUIDelegate)
	return self
end

function SettingsUIDelegate:enableVR()
	local v = {
		panelType = PanelType.MoreMenu,
		screenGuiProps = {
			Name = "MoreMenu",
			ResetOnSpawn = false,
			DisplayOrder = -1,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		},
	}
	local ui = UIManager.getInstance():createUI(v)
	if ui == nil then
		return
	end
	local panelObject = ui.panelObject
	local observableValue = Observable.ObservableValue.new(self._settingsHub.Visible)
	self._surfaceGuiEnabledConnection = observableValue:connect(function()
		panelObject.Enabled = observableValue:get()
	end)
	self:connectWindowsVisibility(observableValue)
	UIManager.getInstance():connectPanelVisibility(PanelType.MoreMenu, observableValue)
	self._originalShieldConfig = {}
	setFieldWithBackup(self._settingsHub.ClippingShield, self._originalShieldConfig, "Parent", panelObject) -- inferred equivalent call
	setFieldWithBackup(self._settingsHub.ClippingShield, self._originalShieldConfig, "Size", UDim2.new(1, 0, 1, 0)) -- inferred equivalent call
	setFieldWithBackup(self._settingsHub.ClippingShield, self._originalShieldConfig, "Position", UDim2.new(0, 0, 0, 0)) -- inferred equivalent call
	if self._settingsHub.DarkenBackground then
		self._backgroundUICorner = Create("UICorner")({
			CornerRadius = Theme.MenuContainerCornerRadius,
			Parent = self._settingsHub.DarkenBackground,
		})
	end

	self._vrEnabled = true
	if self._topBarConnection == nil then
		local vrHub = require(CorePackages.Workspace.Packages.VrCommon).VRHub
		local observableValue2 = Observable.ObservableValue.new(vrHub.ShowTopBar)
		self._topBarConnection = vrHub.ShowTopBarChanged.Event:connect(function()
			observableValue2:set(vrHub.ShowTopBar)
		end)
		UIManager.getInstance():connectTopBarVisibility(observableValue2)

		local chrome = RobloxGui.Modules.Chrome
		local Service = require(chrome.ChromeShared.Service)
		Service:onTriggerVRToggleButton():connect(function(showTopBar)
			vrHub:SetShowTopBar(showTopBar)
		end)
		Service:connectTopBarVisibility(observableValue2)
	end
	self:setVersionTextSize()
end

function SettingsUIDelegate:isInputEventNeededBySettings(input, p, input2): boolean
	if self._vrEnabled then
		if self._userGui == nil then
			self._userGui = require(RobloxGui.Modules.VR.UserGui)
		end
		if self._userGui:isInputNeededForOpenVRMenu(input2) then
			if self._openVRMenuHandler == nil then
				self._openVRMenuHandler = self._userGui:getOpenVRMenuHandler()
			end
			local openVRMenuHandler = self._openVRMenuHandler
			openVRMenuHandler(input, p, input2)
			return false
		end

		if input2.KeyCode == Enum.KeyCode.Thumbstick2 then
			return true
		end
	end
	return false
end

function SettingsUIDelegate:disableVR()
	if not self._vrEnabled then
		return
	end
	restoreFieldFromBackup(self._settingsHub.ClippingShield, self._originalShieldConfig, "Parent") -- inferred equivalent call
	restoreFieldFromBackup(self._settingsHub.ClippingShield, self._originalShieldConfig, "Size") -- inferred equivalent call
	restoreFieldFromBackup(self._settingsHub.ClippingShield, self._originalShieldConfig, "Position") -- inferred equivalent call
	self._originalShieldConfig = nil
	if self._backgroundUICorner then
		self._backgroundUICorner.Parent = nil
		self._backgroundUICorner = nil
	end
	if self._surfaceGuiEnabledConnection ~= nil then
		self._surfaceGuiEnabledConnection:disconnect()
	end
	self._openVRMenuHandler = nil
	self:disconnectWindowsVisibility()
	UIManager.getInstance():disconnectPanelVisibility(PanelType.MoreMenu)
	self:restoreVersionTextSize()
	self._vrEnabled = false
end

function SettingsUIDelegate:getAspectRatio()
	if self._vrEnabled then
		local panelSizeInPixel = UIManager.getInstance():getPanelSizeInPixel(PanelType.MoreMenu)
		return panelSizeInPixel.X / panelSizeInPixel.Y
	end
	return v.ASPECT_RATIO
end

function SettingsUIDelegate:getHubBarSize()
	if self._vrEnabled then
		local hubPadding = Theme.HubPadding()
		local sum = 0
		if hubPadding and hubPadding.PaddingLeft then
			sum += hubPadding.PaddingLeft.Offset
		end
		if hubPadding and hubPadding.PaddingRight then
			sum += hubPadding.PaddingRight.Offset
		end
		local panelSizeInPixel = UIManager.getInstance():getPanelSizeInPixel(PanelType.MoreMenu)
		return panelSizeInPixel.X - sum
	end
	return v.HUB_BAR_WIDTH
end

function SettingsUIDelegate:getMenuContainerPositionOverride()
	if self._vrEnabled then
		return {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = Enum.AutomaticSize.X,
		}
	end
	return nil
end

function SettingsUIDelegate:getFullScreenSize()
	if self._vrEnabled then
		local panelSizeInPixel = UIManager.getInstance():getPanelSizeInPixel(PanelType.MoreMenu)
		return panelSizeInPixel.Y
	end
	return RobloxGui.AbsoluteSize.y
end

function SettingsUIDelegate:getDarkBackgroundTheme()
	if self._vrEnabled then
		local styleTokens = fn() -- inferred equivalent call
		return {
			Color = styleTokens.Color.OverMedia.OverMedia_100.Color3,
			Transparency = math.min(math.max(defineFastInt, 0), 100) / 100,
		}
	end
	return {
		Color = Theme.color("DarkenBackground"),
		Transparency = Theme.transparency("DarkenBackground"),
	}
end

function SettingsUIDelegate:updatePanelVisibility(observableValue)
	for _, windowsVisibilityValue in self._windowsVisibilityValues do
		if windowsVisibilityValue then
			if InExperienceUIVRIXP:isMovePanelToCenter() and FFlagSpatialUIFixMenuPanelChatExclusive then
				ChatSelector:HideTemp(PanelType.MoreMenu, true)
			end
			observableValue:set(true)
			return
		end
	end

	if InExperienceUIVRIXP:isMovePanelToCenter() and FFlagSpatialUIFixMenuPanelChatExclusive then
		ChatSelector:HideTemp(PanelType.MoreMenu, false)
	end
	observableValue:set(false)
end

local function fn2(callback)
	local gameInviteModalManager = require(CorePackages.Workspace.Packages.GameInvite).GameInviteModalManager

	local eventConnection = gameInviteModalManager.ToggleGameInviteModalEvent.Event:Connect(function(p)
		callback("GameInvite", p)

		if InExperienceUIVRIXP:isMovePanelToCenter() and defineFastFlag then
			if p then
				ChatSelector:HideTemp("SettingsMenu", true)
			else
				ChatSelector:HideTemp("SettingsMenu", false)
			end
		end
	end)

	return function()
		if eventConnection then
			eventConnection:Disconnect()
			eventConnection = nil
		end
	end
end

local function fn3(callback)
	local GuiService = game:GetService("GuiService")

	local inspectPlayerFromUserIdWithCtxRequestConnection = GuiService.InspectPlayerFromUserIdWithCtxRequest:Connect(function()
		callback("InspectAndBuy", true)
	end)
	local closeInspectMenuRequestConnection = GuiService.CloseInspectMenuRequest:Connect(function()
		callback("InspectAndBuy", false)
	end)
	local inspectMenuEnabledChangedSignalConnection = GuiService.InspectMenuEnabledChangedSignal:Connect(function(flag)
		if not flag then
			callback("InspectAndBuy", false)
		end
	end)

	return function()
		if inspectPlayerFromUserIdWithCtxRequestConnection then
			inspectPlayerFromUserIdWithCtxRequestConnection:Disconnect()
			inspectPlayerFromUserIdWithCtxRequestConnection = nil
		end
		if closeInspectMenuRequestConnection then
			closeInspectMenuRequestConnection:Disconnect()
			closeInspectMenuRequestConnection = nil
		end
		if inspectMenuEnabledChangedSignalConnection then
			inspectMenuEnabledChangedSignalConnection:Disconnect()
			inspectMenuEnabledChangedSignalConnection = nil
		end
	end
end

function SettingsUIDelegate:connectWindowsVisibility(observableValue)
	local function fn4(key: string, windowsVisibilityValue: boolean)
		self._windowsVisibilityValues[key] = windowsVisibilityValue
		self:updatePanelVisibility(observableValue)
	end

	local function fn5(callback)
		local settingsShowSignalConnection = self._settingsHub.SettingsShowSignal:connect(function(p)
			callback("SettingsHub", p)
		end)

		return function()
			if settingsShowSignalConnection then
				settingsShowSignalConnection:Disconnect()
				settingsShowSignalConnection = nil
			end
		end
	end

	local list = {
		fn5,
		fn2,
		fn3,
	}

	for _, item in list do
		local windowsDisconnectCallback = item(fn4)
		table.insert(self._windowsDisconnectCallbacks, windowsDisconnectCallback)
	end
end

function SettingsUIDelegate:disconnectWindowsVisibility()
	for _, windowsDisconnectCallback in self._windowsDisconnectCallbacks do
		windowsDisconnectCallback()
	end
	self._windowsDisconnectCallbacks = {}
	self._windowsVisibilityValues = {}
end

function SettingsUIDelegate:isOpenCloseAnimationAllowed(): boolean
	return not self._vrEnabled
end

function SettingsUIDelegate:getMenuContainerExtraSpace()
	if self._vrEnabled then
		local menuContainerPadding = self._settingsHub.MenuContainerPadding
		return menuContainerPadding.PaddingTop.Offset + menuContainerPadding.PaddingBottom.Offset
	end
	return 0
end

local function refreshVersionTextLabelSize(label) -- 2 equivalent calls inferred from this helper
	local udim = UDim2.new(0.2, -6, 1, 0)
	label.Size = if coreScriptVersionEnabled then UDim2.new(0, label.TextBounds.X + 6, 1, 0) else udim
end

function SettingsUIDelegate:setVersionTextSize()
	local children = self._settingsHub.VersionContainer:GetChildren()
	for _, label in children do
		if label:IsA("TextLabel") then
			self._originalVersionTextSizes[label] = label.TextSize
			label.TextSize = Theme.textSize(defineFastInt2 / 100)
			refreshVersionTextLabelSize(label) -- inferred equivalent call
		end
	end
end

function SettingsUIDelegate:restoreVersionTextSize()
	local children = self._settingsHub.VersionContainer:GetChildren()
	for _, label in children do
		if label:IsA("TextLabel") and self._originalVersionTextSizes[label] then
			label.TextSize = self._originalVersionTextSizes[label]
			refreshVersionTextLabelSize(label) -- inferred equivalent call
			self._originalVersionTextSizes[label] = nil
		end
	end
	self._originalVersionTextSizes = {}
end

return SettingsUIDelegate