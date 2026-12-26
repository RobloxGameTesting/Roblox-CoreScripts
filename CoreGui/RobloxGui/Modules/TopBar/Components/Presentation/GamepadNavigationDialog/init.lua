local CorePackages = game:GetService("CorePackages")
local AppStorageService = game:GetService("AppStorageService")
local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local React = require(CorePackages.Packages.React)

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)
local UIBlox = require(CorePackages.Packages.UIBlox)
local RoactAppExperiment = require(CorePackages.Packages.RoactAppExperiment)

local withStyle = UIBlox.Core.Style.withStyle
local GamepadNavigationDialogShowCounter = require(script.GamepadNavigationDialogShowCounter)

local parent = script.Parent.Parent
local Package = script.Parent.Parent.Parent
local actions = parent.Parent.Actions
local SetGamepadNavigationDialogOpen = require(actions.SetGamepadNavigationDialogOpen)

local GetFStringGamepadNavigationDialogABTestLayerName = require(Package.Flags.GetFStringGamepadNavigationDialogABTestLayerName)

local FFlagAlwaysShowGamepadNavigationDialog = require(Package.Flags.FFlagAlwaysShowGamepadNavigationDialog)

local FFlagTopBarDeprecateGamepadNavigationDialogRodux = require(Package.Flags.FFlagTopBarDeprecateGamepadNavigationDialogRodux)

local function GamepadNavigationDialogContainer(_)
	local isGamepadNavigationDialogOpen, setIsGamepadNavigationDialogOpen = React.useState(false)

	React.useEffect(function()
		local gamepadConnectedConnection
		local function disconnectGamepadConnected() -- 1 equivalent call inferred from this helper
			if gamepadConnectedConnection then
				gamepadConnectedConnection:Disconnect()
				gamepadConnectedConnection = nil
			end
		end
		if UserInputService:GetGamepadConnected(Enum.UserInputType.Gamepad1) then
			setIsGamepadNavigationDialogOpen(true)
		else
			gamepadConnectedConnection = UserInputService.GamepadConnected:Connect(function()
				setIsGamepadNavigationDialogOpen(true)
				disconnectGamepadConnected() -- inferred equivalent call
			end)
		end

		GuiService:GetPropertyChangedSignal("MenuIsOpen"):Connect(disconnectGamepadConnected)

		return disconnectGamepadConnected
	end, {})

	if isGamepadNavigationDialogOpen then
		return (React.createElement(GamepadNavigationDialogShowCounter, {
			isGamepadNavigationDialogEnabled = FFlagAlwaysShowGamepadNavigationDialog,
			selectButtonDismissesGamepadNavigationDialog = false,
			appStorageKey = "GamepadMenuVirtualCursorPromptShown",
			maxShownCount = 1,
			isGamepadNavigationDialogOpen = isGamepadNavigationDialogOpen,
			SetGamepadNavigationDialogOpen = setIsGamepadNavigationDialogOpen,
		}))
	end
	return nil
end

local fStringGamepadNavigationDialogABTestLayerName = GetFStringGamepadNavigationDialogABTestLayerName()
local result = RoactAppExperiment.connectUserLayer(
	{ fStringGamepadNavigationDialogABTestLayerName },
	function(dict, _)
		local v = dict[fStringGamepadNavigationDialogABTestLayerName] or {}
		return {
			isGamepadNavigationDialogEnabled = FFlagAlwaysShowGamepadNavigationDialog
				or v.isGamepadNavigationDialogEnabled,
			selectButtonDismissesGamepadNavigationDialog = v.selectButtonDismissesGamepadNavigationDialog,
			appStorageKey = "GamepadMenuVirtualCursorPromptShown",
			maxShownCount = 1,
		}
	end
)(GamepadNavigationDialogShowCounter)

if FFlagTopBarDeprecateGamepadNavigationDialogRodux then
	return GamepadNavigationDialogContainer
end
return RoactRodux.connect(function(p)
	return { isGamepadNavigationDialogOpen = p.displayOptions.isGamepadNavigationDialogOpen }
end, function(callback)
	return {
		SetGamepadNavigationDialogOpen = function(gamepadNavigationDialogOpen)
			return callback(SetGamepadNavigationDialogOpen(gamepadNavigationDialogOpen))
		end,
	}
end)(result)