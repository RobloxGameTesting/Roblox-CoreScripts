local CoreGui = game:GetService("CoreGui")
local FocusNavigationUtils = script:FindFirstAncestor("FocusNavigationUtils")
local parent = FocusNavigationUtils.Parent
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local useFocusGuiObject = ReactFocusNavigation.useFocusGuiObject
local Responsive = require(parent.Responsive)
local useIsSpatial = Responsive.useIsSpatial
local usePreferredInput = Responsive.usePreferredInput
local Input = Responsive.Input
local useDescendantHasFocus = require(script.Parent.useDescendantHasFocus)

local function useFocusOnMount(callback, flag: boolean?)
	local v = flag == nil or flag

	local focusGuiObject = useFocusGuiObject()
	local state, setState = React.useState(nil)

	local callback2 = React.useCallback(function(guiObject)
		if callback then
			if type(callback) == "function" then
				callback(guiObject)
			elseif type(callback) == "table" then
				callback.current = guiObject
			end
		end

		if guiObject == nil then
			setState(nil)
			return
		end
		if not guiObject:IsA("GuiObject") then
			warn("useFocusOnMount: ref is not a GuiObject")
			return
		end
		setState(guiObject)
	end, { callback })

	local isDirectional = usePreferredInput() == Input.Directional
	local isSpatial = useIsSpatial()

	local callback3 = React.useCallback(function(instance)
		if not instance:IsDescendantOf(CoreGui) then
			return
		end
		if isDirectional and not isSpatial then
			focusGuiObject(instance)
		end
	end, { isDirectional, isSpatial, focusGuiObject })

	local ref = React.useRef(false)
	local ref2 = React.useRef(false)
	local descendantHasFocus = useDescendantHasFocus(state)
	local ref3 = React.useRef(nil)

	React.useEffect(function()
		if not state then
			ref.current = false
			ref2.current = false
			return
		end

		if not ref.current then
			callback3(state)
			ref.current = true
		end

		if v and not ref2.current and descendantHasFocus then
			ref2.current = true
		end

		local descendantAddedConnection = if v and not ref2.current
			then state.DescendantAdded:Connect(function(guiObject)
				if not ref3.current and guiObject:IsA("GuiObject") and guiObject.Selectable then
					ref3.current = task.delay(0.1, function()
						callback3(state)
						ref3.current = nil
					end)
				end
			end)
			else nil

		return function()
			if descendantAddedConnection then
				descendantAddedConnection:Disconnect()
			end
			if ref3.current then
				task.cancel(ref3.current)
				ref3.current = nil
			end
		end
	end, { state, v, callback3, descendantHasFocus })

	return callback2
end

return useFocusOnMount