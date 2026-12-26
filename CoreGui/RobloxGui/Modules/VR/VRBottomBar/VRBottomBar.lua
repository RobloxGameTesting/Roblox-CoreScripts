local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local TelemetryService = game:GetService("TelemetryService")
local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local VRService = game:GetService("VRService")

local Cryo = require(CorePackages.Packages.Cryo)
local Otter = require(CorePackages.Packages.Otter)
local React = require(CorePackages.Packages.React)
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local UIBlox = require(CorePackages.Packages.UIBlox)
local BaseMenu = UIBlox.App.Menu.BaseMenu
local SystemBar = UIBlox.App.Navigation.SystemBar
local Placement = UIBlox.App.Navigation.Enum.Placement
local Panel3D = UIBlox.Core.VR.Panel3D
local Constants = UIBlox.Core.VR.Constants
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local withStyle = UIBlox.Core.Style.withStyle
local Images = UIBlox.App.ImageSet.Images

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)
local VRHub = require(CorePackages.Workspace.Packages.VrCommon).VRHub
local VRUtil = require(CorePackages.Workspace.Packages.VrCommon).VRUtil
local default = require(RobloxGui.Modules.VoiceChat.VoiceChatServiceManager).default
local VoiceChatConstants = require(RobloxGui.Modules.VoiceChat.Constants)

local ExternalEventConnection = require(CorePackages.Workspace.Packages.RoactUtils).ExternalEventConnection

local FFlagEnableUIManagerPackgify = require(CorePackages.Workspace.Packages.SharedFlags).FFlagEnableUIManagerPackgify
local panelType, registerRoactPanel, v, constants

if FFlagEnableUIManagerPackgify then
	local VrSpatialUi = require(CorePackages.Workspace.Packages.VrSpatialUi)
	constants = VrSpatialUi.Constants
	panelType = constants.PanelType
	registerRoactPanel = VrSpatialUi.registerRoactPanel
	v = VrSpatialUi.UIManager
else
	local modules = RobloxGui:WaitForChild("Modules")
	local uiManager = modules:WaitForChild("UIManager")
	panelType = require(uiManager.Constants).PanelType
	registerRoactPanel = require(uiManager.registerRoactPanel)
	v = require(uiManager.UIManager)
	constants = require(uiManager.Constants)
end

local InGameMenuConstants = require(RobloxGui.Modules.InGameMenuConstants)
local gameSettings = UserSettings().GameSettings
local InGameMenuInit = require(RobloxGui.Modules.InGameMenuInit)
local ChatSelector = require(RobloxGui.Modules.ChatSelector)

local TopBarApp = Roact.PureComponent:extend("TopBarApp")
local VRBarSeparator = require(script.Parent.VRBarSeparator)
local VRBarVoiceIcon = require(script.Parent.VRBarVoiceIcon)
local VRBottomBarAnalytics = require(script.Parent.VRBottomBarAnalytics)
local VRBottomBarType = require(script.Parent.VRBottomBarType)

local EmotesMenuMaster = require(RobloxGui.Modules.EmotesMenu.EmotesMenuMaster)
local FFlagEnableNewBackpack = require(CorePackages.Workspace.Packages.SharedFlags).FFlagEnableNewBackpack
local features = if FFlagEnableNewBackpack then require(CorePackages.Workspace.Packages.System).Features else nil

local v2 = if FFlagEnableNewBackpack
	then require(CorePackages.Workspace.Packages.Backpack)
	else require(RobloxGui.Modules.BackpackScript)
local PlayerListManager = require(RobloxGui.Modules.PlayerList.PlayerListManager)
local StarterPlayer = game:GetService("StarterPlayer")

local enableVRBottomBarWorksBehindObjects = game:GetEngineFeature("EnableVRBottomBarWorksBehindObjects")

local FFlagVRBottomBarDebugPositionConfig = require(RobloxGui.Modules.Flags.FFlagVRBottomBarDebugPositionConfig)

local FIntVRBottomBarPositionOffsetVerticalNumber = require(RobloxGui.Modules.Flags.FIntVRBottomBarPositionOffsetVerticalNumber)

local FIntVRBottomBarPositionOffsetDepthNumber = require(RobloxGui.Modules.Flags.FIntVRBottomBarPositionOffsetDepthNumber)
local IsSpatialRobloxGuiEnabled = require(RobloxGui.Modules.VR.IsSpatialRobloxGuiEnabled)

local SplashScreenManager = require(CorePackages.Workspace.Packages.SplashScreenManager).SplashScreenManager

local GetFIntVRScaleGuiDistance = require(RobloxGui.Modules.Flags.GetFIntVRScaleGuiDistance) or 100
local v3 = GetFIntVRScaleGuiDistance() * 0.01

local defineFastFlag = game:DefineFastFlag("FixVRBottomBarAnalytics", false)

local function safeRequire(userGui) -- 2 equivalent calls inferred from this helper
	local success, result = pcall(require, userGui)
	if success then
		return result
	end
	warn("Failure to Start CoreScript module " .. userGui.Name .. ".\n" .. result)
end

local vector = {
	Y = FIntVRBottomBarPositionOffsetVerticalNumber / 100,
	Z = FIntVRBottomBarPositionOffsetDepthNumber / 100,
}

local _ = 0.2 + vector.Z / 10

local config = {
	Default = {
		dampingRatio = 1,
		frequency = 4.5,
	},
	Slower = {
		dampingRatio = 1,
		frequency = 0.66,
	},
}

local v4 = {
	iconOn = "rbxasset://textures/ui/MenuBar/icon_menu.png",
	iconOff = "rbxasset://textures/ui/MenuBar/icon_menu.png",
	onActivated = function()
		VRHub:SetShowTopBar(true)
		if InGameMenuInit.getOpen() then
			InGameMenuInit.closeInGameMenu()
		else
			InGameMenuInit.openInGameMenu(InGameMenuConstants.MainPagePageKey)
			VRHub:SetShowMoreMenu(false)
		end

		if defineFastFlag then
			local open = InGameMenuInit.getOpen()
			VRBottomBarAnalytics.sendEventToTelemetryV2({
				integrationId = VRBottomBarType.ButtomName.MainMenu,
				isToggleOn = open,
				source = VRBottomBarType.Source.VRBottomBar,
			})
		end
		RbxAnalyticsService:ReportCounter("VR-BottomBar-MainMenu")
	end,
}

local v5 = {
	iconOn = "rbxasset://textures/ui/MenuBar/icon_maximize.png",
	iconOff = "rbxasset://textures/ui/MenuBar/icon_minimize.png",
	onActivated = function()
		if VRHub.ShowTopBar then
			VRHub:SetShowTopBar(false)
			InGameMenuInit.closeInGameMenu()
		else
			VRHub:SetShowTopBar(false)
			VRHub:SetShowTopBar(true)
		end

		if defineFastFlag then
			local showTopBar = VRHub.ShowTopBar
			VRBottomBarAnalytics.sendEventToTelemetryV2({
				integrationId = VRBottomBarType.ButtomName.ToggleGui,
				isToggleOn = showTopBar,
				source = VRBottomBarType.Source.VRBottomBar,
			})
		end
		RbxAnalyticsService:ReportCounter("VR-BottomBar-ToggleGui")
	end,
}

local v6 = {
	iconOn = "rbxasset://textures/ui/MenuBar/icon__backpack.png",
	iconOff = "rbxasset://textures/ui/MenuBar/icon__backpack.png",
	onActivated = function()
		if FFlagEnableNewBackpack then
			if VRHub.ShowTopBar then
				features.toggleVisibility(features.FeatureName.Backpack)
			else
				VRHub:SetShowTopBar(true)
				features.setVisibility(features.FeatureName.Backpack, true)
			end

			if defineFastFlag then
				VRBottomBarAnalytics.sendEventToTelemetryV2({
					integrationId = VRBottomBarType.ButtomName.Inventory,
					isToggleOn = features.getVisibility(features.FeatureName.Backpack),
					source = VRBottomBarType.Source.MoreSubMenu,
				})
			end
		else
			if VRHub.ShowTopBar then
				v2.OpenClose()
			else
				VRHub:SetShowTopBar(true)
				if not v2.IsOpen then
					v2.OpenClose()
				end
			end

			if defineFastFlag then
				local isOpen = v2.IsOpen
				VRBottomBarAnalytics.sendEventToTelemetryV2({
					integrationId = VRBottomBarType.ButtomName.Inventory,
					isToggleOn = isOpen,
					source = VRBottomBarType.Source.MoreSubMenu,
				})
			end
		end
		RbxAnalyticsService:ReportCounter("VR-BottomBar-Backpack")
	end,
}

local v7 = {
	iconOn = "rbxasset://textures/ui/MenuBar/icon_leaderboard.png",
	iconOff = "rbxasset://textures/ui/MenuBar/icon_leaderboard.png",
	onActivated = function()
		if VRHub.ShowTopBar then
			PlayerListManager:SetVisibility(not PlayerListManager:GetSetVisible())
		else
			VRHub:SetShowTopBar(true)
			if not PlayerListManager:GetSetVisible() then
				PlayerListManager:SetVisibility(true)
			end
		end

		if defineFastFlag then
			local setVisible = PlayerListManager:GetSetVisible()
			VRBottomBarAnalytics.sendEventToTelemetryV2({
				integrationId = VRBottomBarType.ButtomName.Leaderboard,
				isToggleOn = setVisible,
				source = VRBottomBarType.Source.MoreSubMenu,
			})
		end
		RbxAnalyticsService:ReportCounter("VR-BottomBar-PlayerList")
	end,
}

local v8 = {
	iconOn = "rbxasset://textures/ui/MenuBar/icon_emote.png",
	iconOff = "rbxasset://textures/ui/MenuBar/icon_emote.png",
	onActivated = function()
		if not VRHub.ShowTopBar then
			VRHub:SetShowTopBar(true)
			if not EmotesMenuMaster:isOpen() then
				EmotesMenuMaster:open()
			end
		elseif EmotesMenuMaster:isOpen() then
			EmotesMenuMaster:close()
		else
			EmotesMenuMaster:open()
		end

		if defineFastFlag then
			local isToggleOn = EmotesMenuMaster:isOpen()
			VRBottomBarAnalytics.sendEventToTelemetryV2({
				integrationId = VRBottomBarType.ButtomName.Emotes,
				isToggleOn = isToggleOn,
				source = VRBottomBarType.Source.MoreSubMenu,
			})
		end
		RbxAnalyticsService:ReportCounter("VR-BottomBar-Emotes")
	end,
}

local v9 = {
	iconOn = "rbxasset://textures/ui/MenuBar/icon_chat.png",
	iconOff = "rbxasset://textures/ui/MenuBar/icon_chat.png",
	onActivated = function()
		if VRHub.ShowTopBar then
			ChatSelector:ToggleVisibility()
			gameSettings.ChatVisible = ChatSelector:GetVisibility()
		else
			VRHub:SetShowTopBar(true)
			if not ChatSelector:GetVisibility() then
				ChatSelector:ToggleVisibility()
				gameSettings.ChatVisible = ChatSelector:GetVisibility()
			end
		end

		if defineFastFlag then
			local chatVisible = gameSettings.ChatVisible
			VRBottomBarAnalytics.sendEventToTelemetryV2({
				integrationId = VRBottomBarType.ButtomName.Chat,
				isToggleOn = chatVisible,
				source = VRBottomBarType.Source.VRBottomBar,
			})
		end
		RbxAnalyticsService:ReportCounter("VR-BottomBar-Chat")
	end,
}

local v10 = {
	iconOn = "rbxasset://textures/ui/MenuBar/icon_safety_on.png",
	iconOff = "rbxasset://textures/ui/MenuBar/icon_safety_on.png",
	onActivated = function()
		VRHub:ToggleSafetyBubble()

		if defineFastFlag then
			local enabled = VRHub.SafetyBubble.enabled
			VRBottomBarAnalytics.sendEventToTelemetryV2({
				integrationId = VRBottomBarType.ButtomName.Safety,
				isToggleOn = enabled,
				source = VRBottomBarType.Source.VRBottomBar,
			})
		end
		RbxAnalyticsService:ReportCounter("VR-BottomBar-Safety")
	end,
}

local v11 = {
	iconOn = "rbxasset://textures/ui/MenuBar/icon_safety_off.png",
	iconOff = "rbxasset://textures/ui/MenuBar/icon_safety_off.png",
	onActivated = function()
		VRHub:ToggleSafetyBubble()

		if defineFastFlag then
			local enabled = VRHub.SafetyBubble.enabled
			VRBottomBarAnalytics.sendEventToTelemetryV2({
				integrationId = VRBottomBarType.ButtomName.Safety,
				isToggleOn = enabled,
				source = VRBottomBarType.Source.VRBottomBar,
			})
		end
		RbxAnalyticsService:ReportCounter("VR-BottomBar-Safety")
	end,
}

local v12 = {
	iconOn = "rbxasset://textures/ui/MenuBar/icon_leave.png",
	iconOff = "rbxasset://textures/ui/MenuBar/icon_leave.png",
	onActivated = function()
		VRHub:SetShowTopBar(true)
		VRHub:SetShowMoreMenu(false)
		if InGameMenuInit then
			if not InGameMenuInit.getOpen() then
				InGameMenuInit.openInGameMenu(InGameMenuConstants.MainPagePageKey)
			end
			InGameMenuInit.openGameLeavePage()
		end

		if defineFastFlag then
			local open = InGameMenuInit.getOpen()
			VRBottomBarAnalytics.sendEventToTelemetryV2({
				integrationId = VRBottomBarType.ButtomName.Leave,
				isToggleOn = open,
				source = VRBottomBarType.Source.VRBottomBar,
			})
		end
		RbxAnalyticsService:ReportCounter("VR-BottomBar-LeaveGame")
	end,
}

local v13 = {
	iconOn = "rbxasset://textures/ui/MenuBar/icon_leave_highlighted.png",
	iconOff = "rbxasset://textures/ui/MenuBar/icon_leave_highlighted.png",
	onActivated = v12.onActivated,
}

local v14 = {
	iconOn = "rbxasset://textures/ui/MenuBar/icon_more.png",
	iconOff = "rbxasset://textures/ui/MenuBar/icon_more.png",
	onActivated = function()
		VRHub:SetShowTopBar(true)
		VRHub:SetShowMoreMenu(not VRHub.ShowMoreMenu)

		if defineFastFlag then
			local showMoreMenu = VRHub.ShowMoreMenu
			VRBottomBarAnalytics.sendEventToTelemetryV2({
				integrationId = VRBottomBarType.ButtomName.MoreSubMenu,
				isToggleOn = showMoreMenu,
				source = VRBottomBarType.Source.VRBottomBar,
			})
		end
		RbxAnalyticsService:ReportCounter("VR-BottomBar-More")
	end,
}

local v15 = {
	iconComponent = VRBarSeparator,
	itemSize = UDim2.new(0, 28, 0, 44),
}

local v16 = {
	icon = "rbxasset://textures/ui/MenuBar/icon_emote.png",
	text = RobloxTranslator:FormatByKey("CoreScripts.TopBar.Emotes"),
	onActivated = function()
		v8.onActivated()
		RbxAnalyticsService:ReportCounter("VR-BottomBar-MoreMenu-Emotes")
	end,
}

local v17 = {
	icon = "rbxasset://textures/ui/MenuBar/icon_leaderboard.png",
	text = RobloxTranslator:FormatByKey("CoreScripts.TopBar.Leaderboard"),
	onActivated = function()
		v7.onActivated()
		RbxAnalyticsService:ReportCounter("VR-BottomBar-MoreMenu-PlayerList")
	end,
}

local v18 = {
	icon = "rbxasset://textures/ui/MenuBar/icon__backpack.png",
	text = RobloxTranslator:FormatByKey("CoreScripts.TopBar.Inventory"),
	onActivated = function()
		v6.onActivated()
		RbxAnalyticsService:ReportCounter("VR-BottomBar-MoreMenu-Backpack")
	end,
}

local v19 = {
	iconOn = Images["icons/controls/publicAudioJoin"],
	iconOff = Images["icons/controls/publicAudioJoin"],
	text = "Join Voice",
	onActivated = function()
		default.pendingConnectionSource = VoiceChatConstants.VOICE_CONNECTION_SOURCE.IN_EXPERIENCE
		default:JoinVoice()
		local isToggleOn = default:ShouldShowJoinVoice()
		VRBottomBarAnalytics.sendEventToTelemetryV2({
			integrationId = VRBottomBarType.ButtomName.JoinVoice,
			isToggleOn = isToggleOn,
			source = VRBottomBarType.Source.VRBottomBar,
		})
	end,
}

local function roundOffset(offset): number -- 2 equivalent calls inferred from this helper
	return offset >= 0 and math.floor(offset * 10 + 0.5) / 10 or math.ceil(offset * 10 - 0.5) / 10
end

function TopBarApp:init()
	self:setState({
		yOffset = vector.Y * v3,
		zOffset = vector.Z * v3,
		moreMenuOpen = false,
		vrMenuOpen = true,
		lookAway = false,
		userGui = VRService.VREnabled and safeRequire(RobloxGui.Modules.VR.UserGui) or Roact.None, -- inferred equivalent call
		hidden = not SplashScreenManager.isFPSAtTarget(),
	})

	self.backpackHasItems = false
	self.emotesLoaded = false

	function self.onTargetFPSSTateChange(flag)
		self:setState({ hidden = not flag })
	end
	SplashScreenManager.addStatusChangeListener(self.onTargetFPSSTateChange)

	function self.getVoiceIcon()
		return {
			iconImageComponent = function(p)
				return React.createElement(
					VRBarVoiceIcon,
					Cryo.Dictionary.join(p, {
						userId = tostring(Players.LocalPlayer.UserId),
						iconStyle = "MicLight",
					})
				)
			end,
			onActivated = function()
				if self.props.voiceState == Enum.VoiceChatState.Failed then
					self.props.voiceChatServiceManager:RejoinPreviousChannel()
				else
					self.props.voiceChatServiceManager:ToggleMic("VRBottomBar")
				end

				if defineFastFlag then
					local isToggleOn = false
					if self.props.voiceState == Enum.VoiceChatState.Joined then
						isToggleOn = true
					end
					VRBottomBarAnalytics.sendEventToTelemetryV2({
						integrationId = VRBottomBarType.ButtomName.Voice,
						isToggleOn = isToggleOn,
						source = VRBottomBarType.Source.VRBottomBar,
					})
				end
				RbxAnalyticsService:ReportCounter("VR-BottomBar-Voice")
			end,
		}
	end

	function self.getDebugYOffsetUp()
		return {
			iconOn = "rbxasset://textures/ui/MenuBar/arrow_up.png",
			iconOff = "rbxasset://textures/ui/MenuBar/arrow_up.png",
			onActivated = function()
				self:setState({
					yOffset = self.state.yOffset + 0.1,
				})
			end,
		}
	end

	function self.getDebugYOffsetDown()
		return {
			iconOn = "rbxasset://textures/ui/MenuBar/arrow_down.png",
			iconOff = "rbxasset://textures/ui/MenuBar/arrow_down.png",
			onActivated = function()
				self:setState({
					yOffset = self.state.yOffset - 0.1,
				})
			end,
		}
	end

	function self.getDebugZOffsetUp()
		return {
			iconOn = "rbxasset://textures/ui/MenuBar/arrow_left.png",
			iconOff = "rbxasset://textures/ui/MenuBar/arrow_left.png",
			onActivated = function()
				self:setState({
					zOffset = self.state.zOffset + 0.1,
				})
			end,
		}
	end

	function self.getDebugZOffsetDown()
		return {
			iconOn = "rbxasset://textures/ui/MenuBar/arrow_right.png",
			iconOff = "rbxasset://textures/ui/MenuBar/arrow_right.png",
			onActivated = function()
				self:setState({
					zOffset = self.state.zOffset - 0.1,
				})
			end,
		}
	end

	function self.getDebugTextLabel()
		return {
			iconComponent = function(byChildren)
				local roundedOffset = roundOffset(self.state.yOffset) -- inferred equivalent call
				local roundedOffset2 = roundOffset(self.state.zOffset) -- inferred equivalent call
				local text = "Y " .. roundedOffset .. ", Z " .. roundedOffset2
				return Roact.createElement("TextLabel", {
					BackgroundTransparency = 1,
					Text = text,
					TextColor3 = Color3.new(1, 1, 1),
					TextWrapped = true,
					TextScaled = true,
					Size = UDim2.fromScale(1, 1),
					[Roact.Children] = byChildren[Roact.Children],
				})
			end,
			itemSize = UDim2.new(0, 44, 0, 44),
		}
	end

	self:setState({
		itemList = { v4, v15, v5, v15, v12 },
		moreItemList = {},
	})

	function self.onShowTopBarChanged()
		if IsSpatialRobloxGuiEnabled then
			return
		end
		if not VRHub.ShowTopBar then
			VRHub:SetShowMoreMenu(false)
		end
		self:setState({ vrMenuOpen = VRHub.ShowTopBar })
	end

	function self.onShowMoreMenuChanged()
		self:setState({ moreMenuOpen = VRHub.ShowMoreMenu })
	end

	function self.updateItemListState()
		local itemList, moreItemList = self:updateItems()
		self:setState({
			itemList = itemList,
			moreItemList = moreItemList,
		})
	end

	function self.onBackpackItemAdded()
		if not self.backpackHasItems then
			self.backpackHasItems = true
			self.updateItemListState()
		end
	end

	function self.onBackpackEmpty()
		if self.backpackHasItems then
			self.backpackHasItems = false
			self.updateItemListState()
		end
	end

	function self.onEmotesLoaded(emotesLoaded)
		if emotesLoaded ~= self.emotesLoaded then
			self.emotesLoaded = emotesLoaded
			self.updateItemListState()
		end
	end

	function self.onVREnabledChanged()
		self:setState({
			userGui = VRService.VREnabled and safeRequire(RobloxGui.Modules.VR.UserGui) or Roact.None, -- inferred equivalent call
		})
	end

	function self.onRenderStepped()
		local userCFrameWorldSpace = VRUtil.GetUserCFrameWorldSpace(Enum.UserCFrame.Head)
		local lookAway = userCFrameWorldSpace.LookVector.Y > -0.2
		if self.state.lookAway ~= lookAway then
			self:setState({ lookAway = lookAway })
		end
	end

	self.fadeTransparency, self.setFadeTransparency = Roact.createBinding(0)
	self.fadeTransparencyMotor = Otter.createSingleMotor(self.fadeTransparency:getValue())
	self.fadeTransparencyMotor:onStep(self.setFadeTransparency)
	self.fadeTransparencyMotor:setGoal(Otter.spring(0, config.Default))

	function self.getAlignedPanelPart()
		local panel = if self.state.userGui then self.state.userGui:getPanel() else nil
		local part = panel and panel:GetPart()

		local isVisible = part
			and (panel:IsPositionLockedType() or panel:IsUIManagerManagedType())
			and (panel:IsVisible() or panel.alwaysUpdatePosition)
		if isVisible then
			return part
		end
	end

	function self.bottomBarPanelOffsetCallback(p)
		local finalPosition = p.finalPosition
		local cameraHeadScale = p.cameraHeadScale
		local alignedPanelPart = self.getAlignedPanelPart()

		if alignedPanelPart then
			local yOffset = self.state.yOffset
			local zOffset = self.state.zOffset

			local userCFrameWorldSpace = VRUtil.GetUserCFrameWorldSpace(Enum.UserCFrame.Head)
			local cframe = CFrame.new(0, 0, zOffset * cameraHeadScale - alignedPanelPart.Size.Z * 0.5)
			local worldCFrame = alignedPanelPart.CFrame:ToWorldSpace(cframe)

			finalPosition = Vector3.new(
				worldCFrame.Position.X,
				userCFrameWorldSpace.Position.Y + yOffset * cameraHeadScale,
				worldCFrame.Position.Z
			)
		end

		return finalPosition
	end

	function self.moreMenuPanelOffsetCallback(p)
		local position = p.finalPosition
		local cameraHeadScale = p.cameraHeadScale
		local alignedPanelPart = self.getAlignedPanelPart()
		if alignedPanelPart then
			local bottomBarPanelOffsetCallback = self.bottomBarPanelOffsetCallback(p)
			local userCFrameWorldSpace = VRUtil.GetUserCFrameWorldSpace(Enum.UserCFrame.Head)
			local cframe = CFrame.new(bottomBarPanelOffsetCallback, userCFrameWorldSpace.Position)

			local v = 0.2 + self.state.zOffset / 10
			v *= v3

			local v20 = FFlagVRBottomBarDebugPositionConfig and (#self.state.itemList - 3) / 2 * v
				or (#self.state.itemList - 2.5) / 2 * v

			local cframe2 = CFrame.new(-v20 * cameraHeadScale, v / 2 * cameraHeadScale, -0.025)
			local cframe3 = cframe:ToWorldSpace(cframe2)

			cframe3 = CFrame.new(cframe3.Position) * alignedPanelPart.CFrame.Rotation

			local cframe4 = CFrame.new(0, #self.state.moreItemList * v / 2 * cameraHeadScale, 0.025)
			cframe3 = cframe3:ToWorldSpace(cframe4)
			position = cframe3.Position
		end

		return position
	end

	function self.moreMenuPanelTiltCallback(p)
		local cframe = p.panelCFrame
		local alignedPanelPart = self.getAlignedPanelPart()

		if alignedPanelPart then
			cframe = CFrame.new(cframe.Position) * alignedPanelPart.CFrame.Rotation
		end
		return cframe
	end
end

function TopBarApp:didMount()
	self.emotesLoaded = EmotesMenuMaster:isEmotesLoaded()
	self.backpackHasItems = v2.IsInventoryEmpty()
	self.updateItemListState()
end

function TopBarApp:updateItems()
	local coreGuiEnabled = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Backpack)
	local starterGuiCoreGuiEnabled = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.EmotesMenu)
	local coreGuiEnabled2 = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Chat)
	local coreGuiEnabled3 = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.PlayerList)

	local list

	if IsSpatialRobloxGuiEnabled then
		list = { v4, v15 }

		if FFlagVRBottomBarDebugPositionConfig then
			list = {
				self.getDebugYOffsetUp(),
				self.getDebugYOffsetDown(),
				self.getDebugZOffsetUp(),
				self.getDebugZOffsetDown(),
				self.getDebugTextLabel(),
				v15,
				v4,
				v15,
			}
		end
	else
		list = { v4, v15, v5 }

		if FFlagVRBottomBarDebugPositionConfig then
			list = {
				self.getDebugYOffsetUp(),
				self.getDebugYOffsetDown(),
				self.getDebugZOffsetUp(),
				self.getDebugZOffsetDown(),
				self.getDebugTextLabel(),
				v15,
				v4,
				v15,
				v5,
			}
		end
	end

	local v = starterGuiCoreGuiEnabled and not (StarterPlayer.UserEmotesEnabled and self.emotesLoaded == false)
	local backpackHasItems = coreGuiEnabled and self.backpackHasItems

	if coreGuiEnabled2 then
		table.insert(list, v9)
	end

	if default:ShouldShowJoinVoiceOnDisconnect() or default:ShouldShowJoinVoice() then
		table.insert(list, v19)
	end

	if self.props.voiceEnabled then
		table.insert(list, self.getVoiceIcon())
	end

	table.insert(list, v15)

	if VRHub.SafetyBubble and VRHub.SafetyBubble.enabled then
		table.insert(list, v10)
	else
		table.insert(list, v11)
	end

	if VRHub.ShowHighlightedLeaveGameIcon then
		table.insert(list, v13)
	else
		table.insert(list, v12)
	end

	local list2 = {}
	if v then
		table.insert(list2, v16)
	end
	if coreGuiEnabled3 then
		table.insert(list2, v17)
	end
	if backpackHasItems then
		table.insert(list2, v18)
	end
	if #list2 > 0 then
		table.insert(list, v14)
	end

	return list, list2
end

function TopBarApp:renderWithStyle(p)
	local y = 0.2 + self.state.zOffset / 10
	y *= v3

	local itemList = self.state.itemList
	local moreItemList = self.state.moreItemList
	local selection = if FFlagVRBottomBarDebugPositionConfig then 7 else 1

	if not self.state.vrMenuOpen then
		selection = if FFlagVRBottomBarDebugPositionConfig then 9 else 3
	elseif self.state.moreMenuOpen and #moreItemList > 0 then
		selection = #itemList
	end

	return Roact.createFragment({
		BottomBarPanel3D = Roact.createElement(
			Panel3D,
			{
				panelName = "BottomBar",
				partSize = if IsSpatialRobloxGuiEnabled
					then Vector2.new(
						(#itemList - 1) * constants.BOTTOM_BAR_BASE_PART_SIZE * workspace.CurrentCamera.HeadScale,
						constants.BOTTOM_BAR_BASE_PART_SIZE * workspace.CurrentCamera.HeadScale
					)
					else Vector2.new((#itemList - 1) * y, y),
				virtualScreenSize = Vector2.new((#itemList - 1) * 50, 50),
				offset = self.state.vrMenuOpen and CFrame.new(0, 0, 0) or CFrame.new(0, -0.5, 0),
				offsetCallback = self.bottomBarPanelOffsetCallback,
				lerp = true,
				tilt = 0,
				anchoring = if IsSpatialRobloxGuiEnabled
					then Constants.AnchoringTypes.PanelManaged
					else Constants.AnchoringTypes.Head,
				faceCamera = true,
				curvature = 0,
				alwaysOnTop = if enableVRBottomBarWorksBehindObjects then true else nil,
				parent = enableVRBottomBarWorksBehindObjects and GuiService.CoreGuiFolder or nil,
				zOffset = 1,
				connectPanelManagerFunction = if IsSpatialRobloxGuiEnabled
					then function(p)
						if p then
							registerRoactPanel(p, panelType.BottomBar)
						else
							v.getInstance():removeRoactPanel(panelType.BottomBar)
						end
					end
					else nil,
			},
			{
				CanvasGroup = Roact.createElement("CanvasGroup", {
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					GroupTransparency = self.fadeTransparency,
					Size = UDim2.new(1, 0, 1, 0),
				}, {
					SystemBar = Roact.createElement(SystemBar, {
						itemList = itemList,
						selection = selection,
						placement = Placement.Bottom,
						hidden = self.state.hidden,
						onSafeAreaChanged = function() end,
						size = UDim2.new(1, 0, 1, 0),
						position = UDim2.new(),
						layoutOrder = 1,
						roundCorners = true,
						buttonStroke = true,
						bgTransparency = 0,
						sortOrder = Enum.SortOrder.LayoutOrder,
					}),
				}),
			}
		),
		MoreMenuPanel3D = self.state.moreMenuOpen and Roact.createElement(
			Panel3D,
			{
				panelName = "MoreMenu",
				partSize = if IsSpatialRobloxGuiEnabled
					then Vector2.new(
						5 * constants.BOTTOM_BAR_BASE_PART_SIZE * workspace.CurrentCamera.HeadScale,
						#moreItemList * constants.BOTTOM_BAR_BASE_PART_SIZE * workspace.CurrentCamera.HeadScale
					)
					else Vector2.new(5 * y, #moreItemList * y),
				virtualScreenSize = Vector2.new(250, #moreItemList * 56 + 8),
				offset = self.state.vrMenuOpen and CFrame.new(0, 0, 0) or CFrame.new(0, -0.5, 0),
				offsetCallback = self.moreMenuPanelOffsetCallback,
				lerp = true,
				tilt = 0,
				tiltCallback = self.moreMenuPanelTiltCallback,
				anchoring = if IsSpatialRobloxGuiEnabled
					then Constants.AnchoringTypes.PanelManaged
					else Constants.AnchoringTypes.Head,
				faceCamera = true,
				alwaysOnTop = if enableVRBottomBarWorksBehindObjects then true else nil,
				parent = enableVRBottomBarWorksBehindObjects and GuiService.CoreGuiFolder or nil,
				connectPanelManagerFunction = if IsSpatialRobloxGuiEnabled
					then function(p)
						if p then
							registerRoactPanel(p, panelType.MoreMenu)
						else
							v.getInstance():removeRoactPanel(panelType.MoreMenu)
						end
					end
					else nil,
				zOffset = 2,
			},
			{
				Content = Roact.createElement("Frame", {
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 1, 0),
				}, {
					MoreMenu = Roact.createElement(BaseMenu, {
						anchorPoint = Vector2.new(0.5, 1),
						buttonProps = moreItemList,
						position = UDim2.new(0.5, 0, 1, -8),
						background = p.Theme.BackgroundContrast,
					}),
					Caret = Roact.createElement(ImageSetLabel, {
						AnchorPoint = Vector2.new(0.5, 1),
						BackgroundTransparency = 1,
						Image = "rbxasset://textures/ui/MenuBar/dropdown-arrow.png",
						ImageColor3 = Color3.fromRGB(25, 27, 29),
						Position = UDim2.new(0.5, 0, 1, 0),
						Size = UDim2.new(0, 24, 0, 10),
					}),
				}),
			}
		),

		ShowHighlightedLeaveGameIconToggled = Roact.createElement(ExternalEventConnection, {
			event = VRHub.ShowHighlightedLeaveGameIconToggled.Event,
			callback = self.updateItemListState,
		}),
		ShowTopBarChanged = Roact.createElement(ExternalEventConnection, {
			event = VRHub.ShowTopBarChanged.Event,
			callback = self.onShowTopBarChanged,
		}),
		ShowMoreMenuChanged = Roact.createElement(ExternalEventConnection, {
			event = VRHub.ShowMoreMenuChanged.Event,
			callback = self.onShowMoreMenuChanged,
		}),
		CoreGuiChanged = Roact.createElement(ExternalEventConnection, {
			event = StarterGui.CoreGuiChangedSignal,
			callback = self.updateItemListState,
		}),
		SafetyBubbleToggled = VRHub.SafetyBubble and Roact.createElement(ExternalEventConnection, {
			event = VRHub.SafetyBubble.Toggled.Event,
			callback = self.updateItemListState,
		}),
		BackpackItemAdded = Roact.createElement(ExternalEventConnection, {
			event = v2.BackpackItemAdded.Event,
			callback = self.onBackpackItemAdded,
		}),
		BackpackEmpty = Roact.createElement(ExternalEventConnection, {
			event = v2.BackpackEmpty.Event,
			callback = self.onBackpackEmpty,
		}),
		EmotesLoaded = Roact.createElement(ExternalEventConnection, {
			event = EmotesMenuMaster.EmotesLoaded.Event,
			callback = self.onEmotesLoaded,
		}),
		RenderStepped = Roact.createElement(ExternalEventConnection, {
			event = RunService.RenderStepped,
			callback = self.onRenderStepped,
		}),
		VREnabled = Roact.createElement(ExternalEventConnection, {
			event = VRService:GetPropertyChangedSignal("VREnabled"),
			callback = self.onVREnabledChanged,
		}),
	})
end

function TopBarApp:render()
	return withStyle(function(p)
		return self:renderWithStyle(p)
	end)
end

function TopBarApp:didUpdate(p, data)
	if data.lookAway ~= self.state.lookAway or data.vrMenuOpen ~= self.state.vrMenuOpen then
		local lookAway = not self.state.vrMenuOpen and self.state.lookAway
		if lookAway then
			self.fadeTransparencyMotor:setGoal(Otter.spring(1, config.Slower))
		else
			self.fadeTransparencyMotor:setGoal(Otter.spring(0, config.Default))
		end
	end

	if self.state.moreMenuOpen and #self.state.moreItemList == 0 then
		VRHub:SetShowMoreMenu(false)
	end

	if
		p.voiceEnabled ~= self.props.voiceEnabled
		or data.yOffset ~= self.state.yOffset
		or data.zOffset ~= self.state.zOffset
	then
		self.updateItemListState()
	end
end

function TopBarApp:willUnmount()
	self.fadeTransparencyMotor:stop()
end

return RoactRodux.UNSTABLE_connect2(nil, nil)(TopBarApp)