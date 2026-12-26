local Package = script.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local InputTypesEnum = require(Package.Enums.InputTypesEnum)
local Responsive = require(parent.Responsive)
local KeyboardHelpPage = require(Package.Components.Keyboard.KeyboardHelpPage)
local GamepadHelpPage = require(Package.Components.Gamepad.GamepadHelpPage)
local TouchHelpPage = require(Package.Components.Touch.TouchHelpPage)
local CCLTouchHelpPageContainer = require(Package.Components.Touch.CCLTouchHelpPage.CCLTouchHelpPageContainer)
local HelpPageInteractionLogger = require(Package.Components.HelpPageInteractionLogger)
local FFlagHelpPageCCL = require(Package.Flags.FFlagHelpPageCCL)
local HelpPageTelemetry = require(Package.Telemetry.HelpPageTelemetry)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local RobloxAppEnums = require(parent.RobloxAppEnums)

local View = Foundation.View
local useDeviceOrientation = RobloxAppHooks.useDeviceOrientation

local function fn(lastInput: string?, isSpatial: boolean, preferredInput: string) -- 1 equivalent call inferred from this helper
	if isSpatial then
		return InputTypesEnum.InputType.SPATIAL_GAMEPAD
	end

	if lastInput == nil then
		lastInput = preferredInput
	end

	if lastInput == Responsive.Input.Pointer then
		return InputTypesEnum.InputType.KEYBOARD
	elseif lastInput == Responsive.Input.Directional then
		return InputTypesEnum.InputType.GAMEPAD
	elseif lastInput == Responsive.Input.Touch then
		return InputTypesEnum.InputType.TOUCH
	end

	return InputTypesEnum.InputType.KEYBOARD
end

local function HelpPageContainer()
	local lastInput = Responsive.useLastInput()
	local isSpatial = Responsive.useIsSpatial()
	local preferredInput = Responsive.usePreferredInput()
	local result = fn(lastInput, isSpatial, preferredInput) -- inferred equivalent call

	if not FFlagHelpPageCCL then
		local orientation = useDeviceOrientation()

		React.useEffect(function()
			HelpPageTelemetry.default:logHelpPageInteraction("Help_Interaction", {
				orientation = orientation,
				last_input_type = result,
			})
		end, { orientation, result })
	end

	local page
	if result == InputTypesEnum.InputType.KEYBOARD then
		page = React.createElement(KeyboardHelpPage)
	elseif result == InputTypesEnum.InputType.GAMEPAD or result == InputTypesEnum.InputType.SPATIAL_GAMEPAD then
		page = React.createElement(GamepadHelpPage, {
			isSpatial = result == InputTypesEnum.InputType.SPATIAL_GAMEPAD,
		})
	elseif result == InputTypesEnum.InputType.TOUCH then
		page = if FFlagHelpPageCCL
			then React.createElement(CCLTouchHelpPageContainer)
			else React.createElement(TouchHelpPage)
	else
		page = React.createElement(View)
	end

	return React.createElement(React.Fragment, nil, {
		Telemetry =
			if FFlagHelpPageCCL then React.createElement(HelpPageInteractionLogger, {
				lastInputType = result,
			}) else nil,

		Page = page,
	})
end

return React.memo(HelpPageContainer)