local CorePackages = game:GetService("CorePackages")
local Packages = CorePackages.Packages
local React = require(Packages.React)
local LuauPolyfill = require(Packages.LuauPolyfill)
local setTimeout = LuauPolyfill.setTimeout
local clearTimeout = LuauPolyfill.clearTimeout

local useTrackerMode = require(script.Parent.useTrackerMode)
local FaceChatUtils = require(script.Parent.Parent.Utils.FaceChatUtils)
local getTrackerMessageText = require(script.Parent.Parent.Utils.getTrackerMessageText)
local useLocalization = require(CorePackages.Workspace.Packages.Localization).Hooks.useLocalization

local FFlagSelfieViewUseExtractedModules = require(script.Parent.Parent.Parent.Flags.FFlagSelfieViewUseExtractedModules)

local TrackerMode = Enum.TrackerMode

return function()
	local ref = React.useRef(FaceChatUtils.getTrackerMode())
	local current = useTrackerMode()

	local localization = useLocalization({
		controlMessageSound = "CoreScripts.TopBar.ControlMessageSound",
		controlMessageMotion = "CoreScripts.TopBar.ControlMessageMotion",
		controlMessageOn = "CoreScripts.TopBar.ControlMessageOn",
		controlMessageOff = "CoreScripts.TopBar.ControlMessageOff",
	})

	local state, setState = React.useState({
		visible = false,
		text = localization.controlMessageMotion,
		status = localization.controlMessageOff,
	})
	local ref2 = React.useRef(nil)
	local function fn()
		if FFlagSelfieViewUseExtractedModules then
			local trackerMessageText = getTrackerMessageText(current, ref.current, localization)
			ref.current = current
			return {
				visible = true,
				text = trackerMessageText.text,
				status = trackerMessageText.status,
			}
		end

		local _controlMessageMotion = localization.controlMessageMotion
		local text
		local _controlMessageOff = localization.controlMessageOff
		local status

		if current ~= TrackerMode.None then
			status = localization.controlMessageOn
			if current == TrackerMode.AudioVideo or current == TrackerMode.Video then
				text = localization.controlMessageMotion
			else
				text = localization.controlMessageSound
			end
		else
			status = localization.controlMessageOff
			if ref.current == TrackerMode.Audio then
				text = localization.controlMessageSound
			else
				text = localization.controlMessageMotion
			end
		end

		ref.current = current

		return {
			visible = true,
			text = text,
			status = status,
		}
	end
	React.useEffect(function()
		if ref2.current then
			clearTimeout(ref2.current)
		end
		setState(fn())
		ref2.current = setTimeout(function()
			setState({
				visible = false,
				text = state.text,
				status = state.status,
			})
		end, 2000)
	end, { current })
	return state
end