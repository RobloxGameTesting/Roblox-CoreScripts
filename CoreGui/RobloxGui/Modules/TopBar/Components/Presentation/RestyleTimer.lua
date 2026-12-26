local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Chrome = RobloxGui.Modules.Chrome

local Stores = require(CorePackages.Workspace.Packages.CoreGuiCommon).Stores
local React = require(CorePackages.Packages.React)
local Signals = require(CorePackages.Packages.Signals)
local SignalsReact = require(CorePackages.Packages.SignalsReact)
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local fFlagTopBarRefactor = require(CorePackages.Workspace.Packages.InExperienceTopBar).Flags.FFlagTopBarRefactor
local RestyleTimer = require(CorePackages.Workspace.Packages.InExperienceCloudPlay.RestyleTimer)
local ChromeUtils = require(Chrome.ChromeShared.Service.ChromeUtils)
local useObservableValue = require(Chrome.ChromeShared.Hooks.useObservableValue)
local enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled()

local GamepadConnector
if SharedFlags.FFlagEnableConsoleExpControls and enabled then
	GamepadConnector = require(script.Parent.Parent.GamepadConnector)
end

local uiLessStore = if SharedFlags.FFlagAddUILessMode and SharedFlags.FIntAddUILessModeVariant ~= 0 and Stores.GetUILessStore
	then Stores.GetUILessStore(false)
	else nil

local computed = Signals.createComputed(function(p)
	return uiLessStore ~= nil and uiLessStore.getUILessModeEnabled(p) and not uiLessStore.getUIVisible(p)
end)
local v = if GamepadConnector == nil then ChromeUtils.ObservableValue.new(true) else GamepadConnector:getShowTopBar()

local function TopBarRestyleTimer(props)
	local observableValue = useObservableValue(props.showTopBar or v)
	local signalState = SignalsReact.useSignalState(computed)
	return React.createElement(RestyleTimer, {
		buttonSize = props.buttonSize,
		layoutOrder = props.layoutOrder,
		onAreaChanged = props.onAreaChanged,
		onAreaRemoved = props.onAreaRemoved,
		isHidden = if fFlagTopBarRefactor
			then nil
			else observableValue == false or props.followsUILessMode == true and signalState,
		isTopBarVisible = if fFlagTopBarRefactor then observableValue ~= false else nil,
	})
end

return TopBarRestyleTimer