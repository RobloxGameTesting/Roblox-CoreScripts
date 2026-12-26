local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local React = require(parent.React)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)

local function useTileHoldAction(data, callback, callback2)
	local guiObject, setGuiObject = React.useState(nil)
	local ref = React.useRef(false)

	local flag = data ~= nil
	local tileRef = React.useCallback(function(p)
		if callback then
			callback(p)
		end

		if flag then
			setGuiObject(p)
		end
	end, { callback, flag })

	local onActivated = React.useCallback(function()
		if ref.current then
			return
		end
		if callback2 then
			callback2()
		end
	end, { callback2 })

	local onHoldCompleted = if data then data.onHoldCompleted else nil
	local onHoldDetected = React.useCallback(function(p)
		if onHoldCompleted then
			onHoldCompleted(nil, p)
		end
	end, { onHoldCompleted })

	local setDisabledForHold = React.useCallback(function(current: boolean)
		ref.current = current
	end, {})

	local holdDetectorProps
	if data and guiObject then
		holdDetectorProps = {
			guiObject = guiObject,
			onHoldDetected = onHoldDetected,
			setDisabledForHold = setDisabledForHold,
			keyCode = data.keyCode,
			focusNavigationEventName = data.focusNavigationEventName,
			disableRegularActionOnHoldIntent = nil,
		}
	end

	return {
		tileRef = tileRef,
		onActivated = onActivated,
		holdDetectorProps = holdDetectorProps,
	}
end

return useTileHoldAction