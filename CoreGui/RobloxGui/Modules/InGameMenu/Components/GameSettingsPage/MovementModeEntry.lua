local CorePackages = game:GetService("CorePackages")
local Players = game:GetService("Players")
local UserGameSettings = UserSettings():GetService("UserGameSettings")

local computerMovementMode = UserGameSettings:GetPropertyChangedSignal("ComputerMovementMode")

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
	[Enum.ComputerMovementMode.KeyboardMouse] = "CoreScripts.InGameMenu.GameSettings.ComputerMoveModeKeyboardMouse",
	[Enum.ComputerMovementMode.ClickToMove] = "CoreScripts.InGameMenu.GameSettings.ComputerMoveModeClickToMove",
	[Enum.ComputerMovementMode.Default] = "CoreScripts.InGameMenu.GameSettings.Default",
}

local dict2 = {
	[Enum.DevComputerMovementMode.KeyboardMouse] = "CoreScripts.InGameMenu.GameSettings.ComputerMoveModeKeyboardMouse",
	[Enum.DevComputerMovementMode.ClickToMove] = "CoreScripts.InGameMenu.GameSettings.ComputerMoveModeClickToMove",
}

local MovementModeEntry = Roact.PureComponent:extend("MovementModeEntry")
MovementModeEntry.validateProps = t.strictInterface({
	LayoutOrder = t.integer,
	canOpen = t.optional(t.boolean),
	canCaptureFocus = t.optional(t.boolean),
})

MovementModeEntry.defaultProps = { canOpen = true }

function MovementModeEntry:init()
	self:setState({
		selectedComputerMode = UserGameSettings.ComputerMovementMode,
		computerOptions = result and result:GetRegisteredComputerMovementModes() or {},
		developerComputerMode = LocalPlayer.DevComputerMovementMode,
	})
end

function MovementModeEntry:render()
	local elements = {
		ComputerMovementModeListener = Roact.createElement(ExternalEventConnection, {
			event = computerMovementMode,
			callback = function()
				self:setState({ selectedComputerMode = UserGameSettings.ComputerMovementMode })
			end,
		}),
		ComputerMovementModeRegisteredListener = result and Roact.createElement(ExternalEventConnection, {
			event = result.ComputerMovementModeRegistered,
			callback = function()
				self:setState({
					computerOptions = result:GetRegisteredComputerMovementModes(),
				})
			end,
		}),
		DevComputerMovementMode = Roact.createElement(ExternalEventConnection, {
			event = devComputerMovementMode,
			callback = function()
				self:setState({ developerComputerMode = LocalPlayer.DevComputerMovementMode })
			end,
		}),
	}

	if #self.state.computerOptions == 0 then
		return Roact.createFragment(elements)
	end

	local flag = self.state.developerComputerMode ~= Enum.DevComputerMovementMode.UserChoice
	local selections = {}
	local selectedIndex = 0

	if not flag then
		for i, computerOption in ipairs(self.state.computerOptions) do
			selections[i] = dict[computerOption]
			assert(selections[i] ~= nil, "Movement mode " .. computerOption.Name .. " has no localization key")

			if self.state.selectedComputerMode.Value == computerOption.Value then
				selectedIndex = i
			end
		end
	end

	elements.MovementModeEntrySelector = Roact.createElement("Frame", {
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
			localizationKey = "CoreScripts.InGameMenu.GameSettings.MovementMode",
			Size = UDim2.new(1, 0, 0, 56),
			Position = UDim2.new(0, 0, 0, 0),
			AnchorPoint = Vector2.new(0, 0),
		}),
		Dropdown = withLocalization({
			placeholder = flag and dict2[self.state.developerComputerMode] or nil,
		})(function(p)
			return Roact.createElement(DropDownSelection, {
				Size = UDim2.new(1, 0, 0, 44),
				Position = UDim2.new(0, 0, 0, 56),
				selections = selections,
				selectedIndex = selectedIndex,
				placeHolderText = p.placeholder,
				enabled = not flag,
				localize = true,
				selectionParentName = "MovementModeEntryDropdown",
				canOpen = self.props.canOpen,
				canCaptureFocus = self.props.canCaptureFocus,
				selectionChanged = function(key)
					UserGameSettings.ComputerMovementMode = self.state.computerOptions[key]
					SendAnalytics(Constants.AnalyticsSettingsChangeName, nil, {}, true)
				end,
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

return MovementModeEntry