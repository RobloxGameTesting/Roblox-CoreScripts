local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local EventIngestService = game:GetService("EventIngestService")
local React = require(CorePackages.Packages.React)
local InputUi = require(CorePackages.Workspace.Packages.InputUi)
local GamepadDisconnectedModal = InputUi.Gamepad.GamepadDisconnectedModal
local useGamepadDisconnectOverlayEffect = InputUi.Gamepad.useGamepadDisconnectOverlayEffect
local InGameMenuConstants = require(CoreGui.RobloxGui.Modules.InGameMenuConstants)
local eventIngest = require(CorePackages.Workspace.Packages.Analytics).AnalyticsReporters.EventIngest
local object = eventIngest.new(EventIngestService)

local function CoreScriptsGamepadDisconnectListener()
	local state, setState = React.useState(false)
	local callback = React.useCallback(function()
		setState(false)
	end, { setState })
	local callback2 = React.useCallback(function()
		setState(true)
	end, { setState })

	useGamepadDisconnectOverlayEffect(callback2, callback, object, "InExperience")

	if state then
		return React.createElement("ScreenGui", {
			DisplayOrder = InGameMenuConstants.DisplayOrder.HeadsetDisconnectedDialog,
			IgnoreGuiInset = true,
			OnTopOfCoreBlur = true,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		}, {
			GamepadDisconnectedModal = React.createElement(GamepadDisconnectedModal),
		})
	end
	return nil
end

return CoreScriptsGamepadDisconnectListener