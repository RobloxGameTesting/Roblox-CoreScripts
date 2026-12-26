local Package = script.Parent.Parent
local parent = Package.Parent

local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local SocialStopwatch = require(parent.SocialStopwatch)

local Constants = require(Package.Constants)
local EventNames = require(Package.Analytics.EventNames)
local getCaptureShortcutSetupKeys = require(Package.Utils.getCaptureShortcutSetupKeys)
local TakeCapture = require(Package.Thunks.TakeCapture)

local useAnalytics = require(Package.Analytics.useAnalytics)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useEffect = React.useEffect
local useKeyboardEnabled = require(Package.Hooks.useKeyboardEnabled)
local usePlayShutterSound = require(Package.Hooks.usePlayShutterSound)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

local function fn(): boolean -- 1 equivalent call inferred from this helper
	local captureShortcutSetupKeys = getCaptureShortcutSetupKeys()
	for _, keyCode in captureShortcutSetupKeys do
		if UserInputService:IsKeyDown(keyCode) then
			return true
		end
	end
	return false
end

return function()
	local analytics = useAnalytics()
	local dispatch = useDispatch()

	local result = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].IsActive
	end)

	local result2 = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].IsCapturesCoreGuiEnabled
	end)

	local playShutterSound = usePlayShutterSound()
	local keyboardEnabled = useKeyboardEnabled()

	useEffect(function()
		if not keyboardEnabled then
			return
		end

		if not result2 then
			return
		end

		local function fn2()
			playShutterSound()

			if not SocialStopwatch.Stopwatch.get(SocialStopwatch.Events.CaptureTaken) then
				SocialStopwatch.Stopwatch.start(SocialStopwatch.Events.CaptureTaken)
			end
			analytics.fireEvent(EventNames.CapturesEntrypointActivated)
			analytics.fireEvent(EventNames.CapturesDesktopHotkeyCaptureTriggered)
			dispatch(TakeCapture())
		end

		ContextActionService:BindCoreAction(
			"CaptureShortcutAction",
			function(_, userInputState)
				if userInputState == Enum.UserInputState.Begin and fn() then -- inferred equivalent call
					fn2()
					return Enum.ContextActionResult.Sink
				end
				return Enum.ContextActionResult.Pass
			end,
			false,
			Enum.KeyCode.One
		)

		return function()
			ContextActionService:UnbindCoreAction("CaptureShortcutAction")
		end
	end, { result, result2, keyboardEnabled })
end