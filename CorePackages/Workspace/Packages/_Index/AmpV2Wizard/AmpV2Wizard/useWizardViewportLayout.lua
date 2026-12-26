local parent = script.Parent
local parent2 = parent.Parent
local React = require(parent2.React)
local Responsive = require(parent2.Responsive)
local getWizardViewportLayout = require(parent.getWizardViewportLayout)

local function useWizardViewportLayout()
	local deviceInsets = Responsive.useDeviceInsets()
	local state, setState = React.useState(nil)
	local callback = React.useCallback(function(guiObject)
		if guiObject == nil then
			return
		end
		local rect = Rect.new(guiObject.AbsolutePosition, guiObject.AbsolutePosition + guiObject.AbsoluteSize)
		setState(function(rect2: Rect?)
			return if rect2 == rect then rect2 else rect
		end)
	end, {})

	local guiObject = Responsive.HardwareSafeAreaInsets.fullscreenGui()
	local rect = Rect.new(guiObject.AbsolutePosition, guiObject.AbsolutePosition + guiObject.AbsoluteSize)

	local wizardViewportLayout
	if state and state.Width > 0 and state.Height > 0 then
		wizardViewportLayout = getWizardViewportLayout(state, rect, deviceInsets)
	end

	return wizardViewportLayout, callback
end

return useWizardViewportLayout