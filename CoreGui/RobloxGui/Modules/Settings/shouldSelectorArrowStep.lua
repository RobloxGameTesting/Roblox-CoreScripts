local FFlagSettingsSelectorStepOnPressOnly = require(script.Parent.Flags.FFlagSettingsSelectorStepOnPressOnly)

local function shouldSelectorArrowStep(userInputType, flag: boolean, flag2: boolean): boolean
	if FFlagSettingsSelectorStepOnPressOnly then
		return userInputType == Enum.UserInputType.MouseButton1 or userInputType == Enum.UserInputType.Touch
	end
	return flag or flag2 and userInputType == Enum.UserInputType.MouseButton1
end

return shouldSelectorArrowStep