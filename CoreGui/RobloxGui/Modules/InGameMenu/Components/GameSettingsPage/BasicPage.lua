local Players = game:GetService("Players")
local UserGameSettings = UserSettings():GetService("UserGameSettings")
local GuiService = game:GetService("GuiService")
local CorePackages = game:GetService("CorePackages")
local VRService = game:GetService("VRService")
local RobloxGui = game:GetService("CoreGui"):WaitForChild("RobloxGui")
local UserInputService = game:GetService("UserInputService")

local platform = UserInputService:GetPlatform()
local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local RoactRodux = InGameMenuDependencies.RoactRodux
local t = InGameMenuDependencies.t
local UIBlox = InGameMenuDependencies.UIBlox

local LocalPlayer = Players.LocalPlayer
local devEnableMouseLock = LocalPlayer:GetPropertyChangedSignal("DevEnableMouseLock")

local isUsingCameraYInverted = UserGameSettings:GetPropertyChangedSignal("IsUsingCameraYInverted")

local FocusHandler = require(script.Parent.Parent.Connection.FocusHandler)

local Package = script.Parent.Parent.Parent

local Divider = require(Package.Components.Divider)
local ExternalEventConnection = require(Package.Utility.ExternalEventConnection)
local Page = require(Package.Components.Page)
local ThemedTextLabel = require(Package.Components.ThemedTextLabel)

local withLocalization = require(Package.Localization.withLocalization)
local Assets = require(Package.Resources.Assets)

local SetCurrentPage = require(Package.Actions.SetCurrentPage)

local AutoPropertyToggleEntry = require(script.Parent.AutoPropertyToggleEntry)
local SafetyBubbleModeEntry = require(script.Parent.SafetyBubbleModeEntry)
local ComfortSettingsEntry
if game:GetEngineFeature("VRMoreComfortSettings") then
	ComfortSettingsEntry = require(script.Parent.ComfortSettingsEntry)
end
local CameraModeEntry = require(script.Parent.CameraModeEntry)
local CameraSensitivityEntry = require(script.Parent.CameraSensitivityEntry)
local CategoryHeader = require(script.Parent.CategoryHeader)
local DeviceSelectionEntry = require(script.Parent.DeviceSelectionEntry)
local GraphicsQualityEntry = require(script.Parent.GraphicsQualityEntry)
local MovementModeEntry = require(script.Parent.MovementModeEntry)
local ToggleEntry = require(script.Parent.ToggleEntry)
local VolumeEntry = require(script.Parent.VolumeEntry)

local SendAnalytics = require(Package.Utility.SendAnalytics)
local Constants = require(Package.Resources.Constants)

local Foundation = require(CorePackages.Packages.Foundation)
local FFlagCoreUiMigrateUIBloxToFoundation = require(CorePackages.Workspace.Packages.SharedFlags).FFlagCoreUiMigrateUIBloxToFoundation

local fn = if FFlagCoreUiMigrateUIBloxToFoundation
	then Foundation.UNSTABLE.withCursorMigration
	else UIBlox.App.SelectionImage.withSelectionCursorProvider

local v =
	if FFlagCoreUiMigrateUIBloxToFoundation then Foundation.Enums.CursorType else UIBlox.App.SelectionImage.CursorKind
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local Flags = Package.Flags
local GetFFlagIGMGamepadSelectionHistory = require(Flags.GetFFlagIGMGamepadSelectionHistory)
local GetFFlagAlwaysShowVRToggle = require(RobloxGui.Modules.Flags.GetFFlagAlwaysShowVRToggle)

local vrMoreComfortSettings = game:GetEngineFeature("VRMoreComfortSettings")

local vrEnabled = UserGameSettings:GetPropertyChangedSignal("VREnabled")
local IsVRAppBuild = require(CorePackages.Workspace.Packages.AppCommonLib).IsVRAppBuild

local BasicPage = Roact.PureComponent:extend("BasicPage")
BasicPage.validateProps = t.strictInterface({
	switchToAdvancedPage = t.callback,
	switchToVRComfortSettingsPage = t.callback,
	pageTitle = t.string,
	isMenuOpen = t.boolean,
	currentPage = t.optional(t.string),
	canCaptureFocus = t.optional(t.boolean),
	canGamepadCaptureFocus = t.optional(t.boolean),
	vrService = t.optional(t.union(t.Instance, t.table)),
	isVRAppBuild = t.optional(t.callback),
	currentZone = GetFFlagIGMGamepadSelectionHistory() and t.optional(t.number) or nil,
})

BasicPage.defaultProps = {
	vrService = VRService,
	isVRAppBuild = IsVRAppBuild,
}

local VREnabled = UserGameSettings.VREnabled

function BasicPage:init()
	self:setState({
		shiftLockEnabled = LocalPlayer.DevEnableMouseLock,
		fullScreenEnabled = UserGameSettings:InFullScreen(),
		invertedCameraEnabled = UserGameSettings.IsUsingCameraYInverted,
		vrActive = self.props.vrService.VREnabled,
		vrEnabled = UserGameSettings.VREnabled,
		voiceChatEnabled = false,
	})

	self.pageSize, self.setPageSize = Roact.createBinding(UDim2.new(0, 0, 0, 0))

	self.cameraModeButton = Roact.createRef()
	self.volumeButton = Roact.createRef()
end

function BasicPage:didUpdate(p)
	if
		not GetFFlagIGMGamepadSelectionHistory()
		and self.props.canCaptureFocus
		and self.props.canGamepadCaptureFocus
		and (not p.canCaptureFocus or not p.canGamepadCaptureFocus)
	then
		if self.state.vrActive then
			GuiService.SelectedCoreObject = self.volumeButton:getValue()
		else
			GuiService.SelectedCoreObject = self.cameraModeButton:getValue()
		end
	end
end

local function createLayoutOrderGenerator() -- 1 equivalent call inferred from this helper
	local count = 0
	return function()
		count += 1
		return count
	end
end

function BasicPage:renderWithSelectionCursor(callback)
	local layoutOrderGenerator = createLayoutOrderGenerator() -- inferred equivalent call
	local v2 = self.state.voiceChatEnabled and not self.props.isVRAppBuild()
	local v3
	if GetFFlagAlwaysShowVRToggle() then
		v3 = platform == Enum.Platform.Windows or platform == Enum.Platform.UWP
	else
		v3 = (self.state.vrActive or UserGameSettings.HasEverUsedVR) and not self.props.isVRAppBuild()
	end

	return Roact.createElement(Page, {
		pageTitle = self.props.pageTitle,
		position = self.props.position,
	}, {
		FocusHandler = GetFFlagIGMGamepadSelectionHistory() and Roact.createElement(FocusHandler, {
			isFocused = self.props.canCaptureFocus and self.props.canGamepadCaptureFocus,
			shouldForgetPreviousSelection = self.props.currentPage == Constants.MainPagePageKey
				or self.props.currentZone == 0,
			didFocus = function(selectedCoreObject)
				if selectedCoreObject then
					GuiService.SelectedCoreObject = selectedCoreObject
				elseif self.state.vrActive then
					GuiService.SelectedCoreObject = self.volumeButton:getValue()
				else
					GuiService.SelectedCoreObject = self.cameraModeButton:getValue()
				end
			end,
		}) or nil,
		PageContents = Roact.createElement("ScrollingFrame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			CanvasSize = self.pageSize,
			Position = self.props.position,
			Size = UDim2.new(1, 0, 1, 0),
			Selectable = false,
		}, {
			Layout = Roact.createElement("UIListLayout", {
				HorizontalAlignment = Enum.HorizontalAlignment.Right,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				[Roact.Change.AbsoluteContentSize] = function(p)
					self.setPageSize(UDim2.new(0, 0, 0, p.AbsoluteContentSize.Y))
				end,
			}),
			VRControlsHeader = if self.state.vrActive
				then Roact.createElement(CategoryHeader, {
					LayoutOrder = layoutOrderGenerator(),
					localizationKey = "CoreScripts.InGameMenu.GameSettings.VrControlsTitle",
				})
				else nil,

			VignetteEnabled = if not vrMoreComfortSettings and self.state.vrActive
				then Roact.createElement(AutoPropertyToggleEntry, {
					LayoutOrder = layoutOrderGenerator(),
					labelKey = "CoreScripts.InGameMenu.GameSettings.VignetteEnabled",
					instance = UserGameSettings,
					valueKey = "VignetteEnabled",
				})
				else nil,

			VRSmoothRotationEnabled = if not vrMoreComfortSettings and self.state.vrActive
				then Roact.createElement(AutoPropertyToggleEntry, {
					LayoutOrder = layoutOrderGenerator(),
					labelKey = "CoreScripts.InGameMenu.GameSettings.VRSmoothRotationEnabled",
					instance = UserGameSettings,
					valueKey = "VRSmoothRotationEnabled",
				})
				else nil,

			VRComfortSettings = if vrMoreComfortSettings and self.state.vrActive
				then Roact.createElement(ComfortSettingsEntry, {
					LayoutOrder = layoutOrderGenerator(),
				})
				else nil,

			VRComfortSettingsPageButton = if vrMoreComfortSettings and self.state.vrActive
				then Roact.createElement("TextButton", {
					LayoutOrder = layoutOrderGenerator(),
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, 54),
					Text = "",
					[Roact.Event.Activated] = self.props.switchToVRComfortSettingsPage,
				}, {
					Text = withLocalization({ text = "CoreScripts.InGameMenu.GameSettings.SwitchToVRComfortSettings" })(function(p)
						return Roact.createElement(ThemedTextLabel, {
							Text = p.text,
							TextXAlignment = Enum.TextXAlignment.Left,
							fontKey = "Body",
							themeKey = "TextDefault",
							Size = UDim2.new(1, -96, 1, 0),
							Position = UDim2.new(0, 24, 0.5, 0),
							AnchorPoint = Vector2.new(0, 0.5),
						})
					end),
					Icon = Roact.createElement(ImageSetLabel, {
						BackgroundTransparency = 1,
						Image = Assets.Images.NavigateForward,
						Size = UDim2.new(0, 36, 0, 36),
						Position = UDim2.new(1, -36, 0.5, 0),
						AnchorPoint = Vector2.new(1, 0.5),
					}),
				})
				else nil,

			VRMode = if v3
				then Roact.createElement(AutoPropertyToggleEntry, {
					LayoutOrder = layoutOrderGenerator(),
					labelKey = "CoreScripts.InGameMenu.GameSettings.VREnabled",
					instance = UserGameSettings,
					valueKey = "VREnabled",
					subtextEnabled = self.state.vrEnabled ~= VREnabled,
					subtextKey = "CoreScripts.InGameMenu.GameSettings.RestartPending",
				})
				else nil,

			VRSafetyBubbleMode = if self.state.vrActive
				then Roact.createElement(SafetyBubbleModeEntry, {
					LayoutOrder = layoutOrderGenerator(),
				})
				else nil,

			VRControlsDivider = if self.state.vrActive
				then Roact.createElement(Divider, {
					LayoutOrder = layoutOrderGenerator(),
					Size = UDim2.new(1, -24, 0, 1),
				})
				else nil,

			CameraHeader = if not self.state.vrActive
				then Roact.createElement(CategoryHeader, {
					LayoutOrder = layoutOrderGenerator(),
					localizationKey = "CoreScripts.InGameMenu.GameSettings.CameraTitle",
				})
				else nil,

			CameraMode = not self.state.vrActive and Roact.createElement(CameraModeEntry, {
				LayoutOrder = layoutOrderGenerator(),
				ButtonRef = self.cameraModeButton,
				canOpen = self.props.canCaptureFocus,
				canCaptureFocus = self.props.canGamepadCaptureFocus,
			}),
			InvertedCamera = not self.state.vrActive
				and self.state.invertedCameraEnabled
				and Roact.createElement(AutoPropertyToggleEntry, {
					LayoutOrder = layoutOrderGenerator(),
					labelKey = "CoreScripts.InGameMenu.GameSettings.InvertedCamera",
					instance = UserGameSettings,
					valueKey = "CameraYInverted",
				}),
			CameraSensitivity = not self.state.vrActive and Roact.createElement(CameraSensitivityEntry, {
				LayoutOrder = layoutOrderGenerator(),
				canCaptureFocus = self.props.canCaptureFocus and self.props.canGamepadCaptureFocus,
				isMenuOpen = self.props.isMenuOpen,
			}),
			CameraDivider = if not self.state.vrActive
				then Roact.createElement(Divider, {
					LayoutOrder = layoutOrderGenerator(),
					Size = UDim2.new(1, -24, 0, 1),
				})
				else nil,

			ControlsHeader = Roact.createElement(CategoryHeader, {
				LayoutOrder = layoutOrderGenerator(),
				localizationKey = "CoreScripts.InGameMenu.GameSettings.ControlsAudio",
			}),
			ShiftLock = not self.state.vrActive and Roact.createElement(AutoPropertyToggleEntry, {
				LayoutOrder = layoutOrderGenerator(),
				labelKey = "CoreScripts.InGameMenu.GameSettings.ShiftLock",
				instance = UserGameSettings,
				valueKey = "ControlMode",
				onValue = Enum.ControlMode.MouseLockSwitch,
				offValue = Enum.ControlMode.Classic,
				lockedToOff = not self.state.shiftLockEnabled,
			}),
			MovementMode = not self.state.vrActive and Roact.createElement(MovementModeEntry, {
				LayoutOrder = layoutOrderGenerator(),
				canOpen = self.props.canCaptureFocus,
				canCaptureFocus = self.props.canGamepadCaptureFocus,
			}),
			VolumeEntry = Roact.createElement(VolumeEntry, {
				LayoutOrder = layoutOrderGenerator(),
				buttonRef = self.volumeButton,
				canCaptureFocus = self.props.canCaptureFocus and self.props.canGamepadCaptureFocus,
				isMenuOpen = self.props.isMenuOpen,
			}),
			HapticsToggle = Roact.createElement(AutoPropertyToggleEntry, {
				LayoutOrder = layoutOrderGenerator(),
				labelKey = "Feature.Accessibility.Header.Haptics",
				instance = UserGameSettings,
				valueKey = "HapticStrength",
				onValue = 1,
				offValue = 0,
			}),
			InputDevice = v2 and Roact.createElement(DeviceSelectionEntry, {
				LayoutOrder = layoutOrderGenerator(),
				deviceType = DeviceSelectionEntry.DeviceType.Input,
				isMenuOpen = self.props.isMenuOpen,
				canOpen = self.props.canCaptureFocus,
				canCaptureFocus = self.props.canGamepadCaptureFocus,
			}),
			OutputDevice = v2 and Roact.createElement(DeviceSelectionEntry, {
				LayoutOrder = layoutOrderGenerator(),
				deviceType = DeviceSelectionEntry.DeviceType.Output,
				isMenuOpen = self.props.isMenuOpen,
				canOpen = self.props.canCaptureFocus,
				canCaptureFocus = self.props.canGamepadCaptureFocus,
			}),
			ControlsDivider = Roact.createElement(Divider, {
				LayoutOrder = layoutOrderGenerator(),
				Size = UDim2.new(1, -24, 0, 1),
			}),

			GraphicsHeader = Roact.createElement(CategoryHeader, {
				LayoutOrder = layoutOrderGenerator(),
				localizationKey = "CoreScripts.InGameMenu.GameSettings.GraphicsTitle",
			}),
			GraphicsQualityEntry = Roact.createElement(GraphicsQualityEntry, {
				LayoutOrder = layoutOrderGenerator(),
				canCaptureFocus = self.props.canCaptureFocus and self.props.canGamepadCaptureFocus,
				isMenuOpen = self.props.isMenuOpen,
			}),
			FullScreen = not self.state.vrActive and Roact.createElement(ToggleEntry, {
				LayoutOrder = layoutOrderGenerator(),
				labelKey = "CoreScripts.InGameMenu.GameSettings.FullScreen",
				checked = self.state.fullScreenEnabled,
				onToggled = function()
					GuiService:ToggleFullscreen()
					SendAnalytics(Constants.AnalyticsSettingsChangeName, nil, {}, true)
				end,
			}),
			GraphicsDivider = Roact.createElement(Divider, {
				LayoutOrder = layoutOrderGenerator(),
				Size = UDim2.new(1, -24, 0, 1),
			}),
			AdvancedSettings = Roact.createElement("TextButton", {
				LayoutOrder = layoutOrderGenerator(),
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 54),
				Text = "",
				SelectionImageObject = callback(v.Square),
				[Roact.Event.Activated] = self.props.switchToAdvancedPage,
			}, {
				Text = withLocalization({ text = "CoreScripts.InGameMenu.GameSettings.SwitchToAdvancedSettings" })(function(p)
					return Roact.createElement(ThemedTextLabel, {
						Text = p.text,
						TextXAlignment = Enum.TextXAlignment.Left,
						fontKey = "Body",
						themeKey = "TextDefault",
						Size = UDim2.new(1, -96, 1, 0),
						Position = UDim2.new(0, 24, 0.5, 0),
						AnchorPoint = Vector2.new(0, 0.5),
					})
				end),
				Icon = Roact.createElement(ImageSetLabel, {
					BackgroundTransparency = 1,
					Image = Assets.Images.NavigateForward,
					Size = UDim2.new(0, 36, 0, 36),
					Position = UDim2.new(1, -36, 0.5, 0),
					AnchorPoint = Vector2.new(1, 0.5),
				}),
			}),
			AdvancedDivider = Roact.createElement(Divider, {
				LayoutOrder = layoutOrderGenerator(),
				Size = UDim2.new(1, -24, 0, 1),
			}),

			ShiftLockEnabledListener = Roact.createElement(ExternalEventConnection, {
				event = devEnableMouseLock,
				callback = function()
					self:setState({ shiftLockEnabled = LocalPlayer.DevEnableMouseLock })
				end,
			}),
			FullScreenListener = Roact.createElement(ExternalEventConnection, {
				event = UserGameSettings.FullscreenChanged,
				callback = function(p)
					self:setState({ fullScreenEnabled = p })

					SendAnalytics(Constants.AnalyticsInGameMenuName, Constants.AnalyticsFullscreenModeName, {
						enabled = p,
					})
				end,
			}),
			CameraYInvertedListener = Roact.createElement(ExternalEventConnection, {
				event = isUsingCameraYInverted,
				callback = function()
					self:setState({
						invertedCameraEnabled = UserGameSettings.IsUsingCameraYInverted,
					})
				end,
			}),
			VRActiveListener = Roact.createElement(ExternalEventConnection, {
				event = self.props.vrService:GetPropertyChangedSignal("VREnabled"),
				callback = function()
					if self.props.vrService.VREnabled then
						UserGameSettings.HasEverUsedVR = true
					end
					self:setState({ vrActive = self.props.vrService.VREnabled })
				end,
			}),
			VREnabledListener = Roact.createElement(ExternalEventConnection, {
				event = vrEnabled,
				callback = function()
					self:setState({ vrEnabled = UserGameSettings.VREnabled })
				end,
			}),
		}),
	})
end

function BasicPage:render()
	return fn(function(callback)
		return self:renderWithSelectionCursor(callback)
	end)
end

function BasicPage:didMount()
	spawn(function()
		local default = require(RobloxGui.Modules.VoiceChat.VoiceChatServiceManager).default
		default:asyncInit()
			:andThen(function()
				self:setState({ voiceChatEnabled = true })
			end)
			:catch(function() end)
	end)
end

return RoactRodux.UNSTABLE_connect2(function(data)
	local canCaptureFocus = data.menuPage == "GameSettings" and data.isMenuOpen and not data.respawn.dialogOpen

	local canGamepadCaptureFocus = data.displayOptions.inputType == Constants.InputType.Gamepad
		and data.currentZone == 1

	local currentZone
	if GetFFlagIGMGamepadSelectionHistory() then
		currentZone = data.currentZone
	end

	return {
		isMenuOpen = data.isMenuOpen,
		currentPage = data.menuPage,
		currentZone = currentZone,
		canCaptureFocus = canCaptureFocus,
		canGamepadCaptureFocus = canGamepadCaptureFocus,
	}
end, function(callback)
	return {
		switchToAdvancedPage = function()
			callback(SetCurrentPage(Constants.advancedSettingsPageKey))
		end,
		switchToVRComfortSettingsPage = function()
			callback(SetCurrentPage(Constants.vrComfortSettingsPageKey))
		end,
	}
end)(BasicPage)