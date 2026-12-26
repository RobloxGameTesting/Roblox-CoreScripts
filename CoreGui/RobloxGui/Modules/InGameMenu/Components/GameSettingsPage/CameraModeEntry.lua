local CorePackages = game:GetService("CorePackages")
local Players = game:GetService("Players")
local UserGameSettings = UserSettings():GetService("UserGameSettings")

local computerCameraMovementMode = UserGameSettings:GetPropertyChangedSignal("ComputerCameraMovementMode")

local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local CoreUtility = require(RobloxGui.Modules.CoreUtility)

local LocalPlayer = Players.LocalPlayer
local result = CoreUtility.waitForChildOfClass(LocalPlayer, "PlayerScripts")
local devComputerMovementMode = LocalPlayer:GetPropertyChangedSignal("DevComputerMovementMode")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local t = InGameMenuDependencies.t

local Package = script.Parent.Parent.Parent

local DropDownSelection = require(Package.Components.DropDownSelection)
local ExternalEventConnection = require(Package.Utility.ExternalEventConnection)

local InputLabel = require(script.Parent.InputLabel)
local DeveloperLockLabel = require(script.Parent.DeveloperLockLabel)

local withLocalization = require(Package.Localization.withLocalization)

local SendAnalytics = require(Package.Utility.SendAnalytics)
local Constants = require(Package.Resources.Constants)

local dict = {
	[Enum.ComputerCameraMovementMode.Classic] = "CoreScripts.InGameMenu.GameSettings.CameraModeClassic",
	[Enum.ComputerCameraMovementMode.Follow] = "CoreScripts.InGameMenu.GameSettings.CameraModeFollow",
	[Enum.ComputerCameraMovementMode.Default] = "CoreScripts.InGameMenu.GameSettings.Default",
	[Enum.ComputerCameraMovementMode.CameraToggle] = "CoreScripts.InGameMenu.GameSettings.CameraModeCameraToggle",
}

local CameraModeEntry = Roact.PureComponent:extend("CameraModeEntry")
CameraModeEntry.validateProps = t.strictInterface({
	LayoutOrder = t.integer,
	canOpen = t.optional(t.boolean),
	canCaptureFocus = t.optional(t.boolean),
	ButtonRef = t.optional(t.union(t.callback, t.table)),
})

CameraModeEntry.defaultProps = { canOpen = true }

function CameraModeEntry:init()
	self:setState({
		selectedComputerMode = UserGameSettings.ComputerCameraMovementMode,
		computerOptions = result and result:GetRegisteredComputerCameraMovementModes() or {},
		developerComputerMode = LocalPlayer.DevComputerCameraMode,
	})
end

function CameraModeEntry:render()
	local elements = {
		ComputerCameraMovementModeListener = Roact.createElement(ExternalEventConnection, {
			event = computerCameraMovementMode,
			callback = function()
				self:setState({ selectedComputerMode = UserGameSettings.ComputerCameraMovementMode })
			end,
		}),
		ComputerCameraMovementModeRegisteredListener = result and Roact.createElement(ExternalEventConnection, {
			event = result.ComputerCameraMovementModeRegistered,
			callback = function()
				self:setState({
					computerOptions = result:GetRegisteredComputerCameraMovementModes(),
				})
			end,
		}),
		LocalPlayerComputerMovementMode = Roact.createElement(ExternalEventConnection, {
			event = devComputerMovementMode,
			callback = function()
				self:setState({ developerComputerMode = LocalPlayer.DevComputerCameraMode })
			end,
		}),
	}

	if #self.state.computerOptions == 0 then
		return Roact.createFragment(elements)
	end

	local flag = self.state.developerComputerMode ~= Enum.DevComputerCameraMovementMode.UserChoice
	local selections = {}
	local selectedIndex = 0

	if not flag then
		for i, computerOption in ipairs(self.state.computerOptions) do
			selections[i] = dict[computerOption]
			assert(selections[i] ~= nil, "Camera movement mode " .. computerOption.Name .. " has no localization key")

			if self.state.selectedComputerMode.Value == computerOption.Value then
				selectedIndex = i
			end
		end
	end

	elements.CameraModeEntrySelector = Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 120),
		BackgroundTransparency = 1,
		LayoutOrder = self.props.LayoutOrder,
		ZIndex = 2,
	}, {
		Padding = Roact.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 24),
			PaddingRight = UDim.new(0, 24),
		}),
		InputLabel = Roact.createElement(InputLabel, {
			localizationKey = "CoreScripts.InGameMenu.GameSettings.CameraMode",
			Size = UDim2.new(1, 0, 0, 56),
			Position = UDim2.new(0, 0, 0, 0),
			AnchorPoint = Vector2.new(0, 0),
		}),
		Dropdown = withLocalization({
			placeholder = flag and dict[self.state.developerComputerMode] or nil,
		})(function(_)
			return Roact.createElement(DropDownSelection, {
				Size = UDim2.new(1, 0, 0, 44),
				Position = UDim2.new(0, 0, 0, 56),
				selections = selections,
				selectedIndex = selectedIndex,
				placeHolderText = self.state.developerComputerMode.Name,
				enabled = not flag,
				localize = true,
				selectionChanged = function(key)
					UserGameSettings.ComputerCameraMovementMode = self.state.computerOptions[key]
					SendAnalytics(Constants.AnalyticsSettingsChangeName, nil, {}, true)
				end,
				selectionParentName = "cameraModeDropdown",
				canOpen = self.props.canOpen,
				canCaptureFocus = self.props.canCaptureFocus,
				ButtonRef = self.props.ButtonRef,
			})
		end),
		LockedLabel = flag and Roact.createElement(DeveloperLockLabel, {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, 0),
			Size = UDim2.new(1, -72, 0.25, 0),
		}),
	})

	return Roact.createFragment(elements)
end

return CameraModeEntry