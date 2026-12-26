local CorePackages = game:GetService("CorePackages")

local React = require(CorePackages.Packages.React)
local Signals = require(CorePackages.Packages.Signals)
local SignalsReact = require(CorePackages.Packages.SignalsReact)

local CoreScriptsRoactCommon = require(CorePackages.Workspace.Packages.CoreScriptsRoactCommon)
local CoreGuiCommon = require(CorePackages.Workspace.Packages.CoreGuiCommon)
local ExpChat = require(CorePackages.Workspace.Packages.ExpChat)

local GamepadConnector = require(script.Parent.GamepadConnector)
local Scrim = CoreScriptsRoactCommon.Scrim

local FFlagEnableUISelector = CoreGuiCommon.Flags.FFlagEnableUISelector

local getUiSelectorSignalStore = if FFlagEnableUISelector then CoreGuiCommon.Stores.GetUiSelectorSignalStore else nil

local function createComputedScrimVisible()
	return Signals.createComputed(function(p)
		local topBarFocused = GamepadConnector:topBarFocused(p)
		local focusNavigationStore = ExpChat.Stores.GetFocusNavigationStore(p)
		local chatInputBarFocused = focusNavigationStore.getChatInputBarFocused(p)
		local visibility = FFlagEnableUISelector and getUiSelectorSignalStore(p).getVisibility(p)
		return topBarFocused or chatInputBarFocused or visibility
	end)
end

local function TopBarScrim()
	local visible = SignalsReact.useSignalBinding(createComputedScrimVisible())

	return React.createElement(Scrim, { Visible = visible })
end

return React.memo(TopBarScrim)