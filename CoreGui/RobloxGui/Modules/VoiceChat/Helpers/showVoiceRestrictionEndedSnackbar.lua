local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")

local React = require(CorePackages.Packages.React)
local ReactRoblox = require(CorePackages.Packages.ReactRoblox)
local Foundation = require(CorePackages.Packages.Foundation)
local LuauPolyfill = require(CorePackages.Packages.LuauPolyfill)
local Signals = require(CorePackages.Packages.Signals)
local SignalsReact = require(CorePackages.Packages.SignalsReact)
local CoreScriptsRootProvider = require(CorePackages.Workspace.Packages.CoreScriptsRoactCommon).CoreScriptsRootProvider
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)
local useSnackbarSlideMotionFromBottom = require(script.Parent.useSnackbarSlideMotionFromBottom)
local setTimeout = LuauPolyfill.setTimeout
local clearTimeout = LuauPolyfill.clearTimeout

local defineFastInt = game:DefineFastInt("VoiceRestrictionEndedSnackbarDismissSeconds", 4)

local currentVoiceRestrictionEndedSnackbar
local currentRoot
local signal, fn = Signals.createSignal(0)

local function unmountSnackbar() -- 1 equivalent call inferred from this helper
	if currentRoot then
		currentRoot:unmount()
		currentRoot = nil
	end
	if currentVoiceRestrictionEndedSnackbar then
		currentVoiceRestrictionEndedSnackbar:Destroy()
		currentVoiceRestrictionEndedSnackbar = nil
	end
end

local function dismissSnackbar(p: number)
	if signal(false) ~= p then
		return
	end
	unmountSnackbar() -- inferred equivalent call
end

local function VoiceRestrictionEndedSnackbar(props)
	local signalState = SignalsReact.useSignalState(signal)
	local snackbarSlideMotionFromBottom = useSnackbarSlideMotionFromBottom()
	local enter = snackbarSlideMotionFromBottom.enter
	local exit = snackbarSlideMotionFromBottom.exit

	React.useEffect(function()
		enter()
		local result = setTimeout(function()
			exit(function()
				props.onDismiss(signalState)
			end)
		end, defineFastInt * 1000)
		return function()
			clearTimeout(result)
		end
	end, { signalState, enter, exit, props.onDismiss })

	return React.createElement(Foundation.Snackbar_DEPRECATED, {
		title = RobloxTranslator:FormatByKey(
			"Feature.InExperienceIntervention.Description.StartNewGameToTurnOnVoiceChat"
		),
		AnchorPoint = snackbarSlideMotionFromBottom.anchorPoint,
		Position = snackbarSlideMotionFromBottom.position,
	})
end

local function mountHost() -- 1 equivalent call inferred from this helper
	local voiceRestrictionEndedSnackbar = Instance.new("ScreenGui")
	voiceRestrictionEndedSnackbar.Name = "VoiceRestrictionEndedSnackbar"
	voiceRestrictionEndedSnackbar.DisplayOrder = 10
	voiceRestrictionEndedSnackbar.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	voiceRestrictionEndedSnackbar.ResetOnSpawn = false

	voiceRestrictionEndedSnackbar.ScreenInsets = Enum.ScreenInsets.None
	voiceRestrictionEndedSnackbar.ClipToDeviceSafeArea = false
	voiceRestrictionEndedSnackbar.Parent = CoreGui
	currentVoiceRestrictionEndedSnackbar = voiceRestrictionEndedSnackbar

	local root = ReactRoblox.createRoot(voiceRestrictionEndedSnackbar)
	currentRoot = root
	return root
end

local function showVoiceRestrictionEndedSnackbar()
	fn(signal(false) + 1)
	if currentRoot then
		return
	end

	mountHost():render(React.createElement(CoreScriptsRootProvider, {}, { -- inferred equivalent call
		Snackbar = React.createElement(VoiceRestrictionEndedSnackbar, {
			onDismiss = dismissSnackbar,
		}),
	}))
end

return showVoiceRestrictionEndedSnackbar