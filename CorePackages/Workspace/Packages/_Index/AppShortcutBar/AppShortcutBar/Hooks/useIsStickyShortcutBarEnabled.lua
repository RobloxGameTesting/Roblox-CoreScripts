local UserInputService = game:GetService("UserInputService")

local AppShortcutBar = script:FindFirstAncestor("AppShortcutBar")
local parent = AppShortcutBar.Parent

local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local Responsive = require(parent.Responsive)
local RoactUtils = require(parent.RoactUtils)
local useProperty = require(parent.GuiObjectUtils).useProperty
local useSignalState = require(parent.SignalsReact).useSignalState
local RobloxAppEnums = require(parent.RobloxAppEnums)
local LoginStatus = RobloxAppEnums.LoginStatus
local AppPage = RobloxAppEnums.AppPage

local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useIsTvRemoteDevice = RoactUtils.Hooks.useIsTvRemoteDevice
local useIsRealGamepadConnected = RoactUtils.Hooks.useIsRealGamepadConnected

local SharedFlags = require(parent.SharedFlags)
local FFlagUseSignalsForAuthenticationStatus = SharedFlags.FFlagUseSignalsForAuthenticationStatus
local FFlagLuaSupportMicroGamepadPreferredInput = SharedFlags.FFlagLuaSupportMicroGamepadPreferredInput
local FFlagStickyShortcutBarTvRemoteWithGamepad = require(AppShortcutBar.Flags).FFlagStickyShortcutBarTvRemoteWithGamepad
local FFlagUnifyShortcutBarQA = SharedFlags.FFlagUnifyShortcutBarQA
local FFlagLuaAppSduiFullTakeoverEnabled = SharedFlags.FFlagLuaAppSduiFullTakeoverEnabled

local getAuthenticationStatusStore = if FFlagUseSignalsForAuthenticationStatus
	then require(parent.AuthenticationStatus).GetAuthenticationStatusStore
	else nil

local function selectUserLoggedIn(p)
	return p.AuthenticationStatus and p.AuthenticationStatus.status == LoginStatus.LOGGED_IN
end

local function useIsStickyShortcutBarEnabled(p: string?)
	local hasFocusedGuiObject = ReactFocusNavigation.useFocusedGuiObject() ~= nil
	local isDirectional = Responsive.usePreferredInput() == Responsive.Input.Directional
	local isPortrait = Responsive.useOrientation() == Responsive.Keys.Portrait
	if FFlagUnifyShortcutBarQA then
		local property = useProperty(UserInputService, "TouchEnabled")
		isPortrait = isPortrait and property
	end

	local v
	if FFlagStickyShortcutBarTvRemoteWithGamepad then
		v = useIsTvRemoteDevice()
	elseif FFlagLuaSupportMicroGamepadPreferredInput then
		v = useProperty(UserInputService, "PreferredInput") == Enum.PreferredInput.MicroGamepad
	else
		v = useIsTvRemoteDevice()
	end

	local isRealGamepadConnected
	if FFlagStickyShortcutBarTvRemoteWithGamepad then
		isRealGamepadConnected = useIsRealGamepadConnected()
	else
		isRealGamepadConnected = false
	end

	local v2
	if FFlagUseSignalsForAuthenticationStatus then
		v2 = useSignalState(getAuthenticationStatusStore(false).getStatus) == LoginStatus.LOGGED_IN
	else
		v2 = useSelector(selectUserLoggedIn)
	end

	return (hasFocusedGuiObject or isDirectional)
		and v2
		and p ~= AppPage.AdjustScreen
		and not (FFlagLuaAppSduiFullTakeoverEnabled and p == AppPage.SduiFullTakeover)
		and not isPortrait
		and (not v or isRealGamepadConnected)
end

return useIsStickyShortcutBarEnabled