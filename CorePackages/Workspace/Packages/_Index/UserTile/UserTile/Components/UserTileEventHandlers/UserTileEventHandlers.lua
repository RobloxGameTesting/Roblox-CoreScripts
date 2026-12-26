local UserTile = script:FindFirstAncestor("UserTile")
local parent = UserTile.Parent

local React = require(parent.React)
local HoldDetector = require(parent.HoldToPlay).HoldDetector
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local InputHandlers = require(parent.InputHandlers)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)

local config = {
	primary = Enum.KeyCode.ButtonA,
	secondary = Enum.KeyCode.ButtonX,
}

local function UserTileEventHandlers(props)
	local tileRef = props.tileRef
	local buttons = props.buttons
	local onTileActivated = props.onTileActivated

	local ref = React.useRef(false)

	local setDisabledForHold = React.useCallback(function(flag: boolean)
		ref.current = flag
		if props.setDisabledForHold then
			props.setDisabledForHold(flag)
		end
	end, { props.setDisabledForHold })

	local v, v2 = React.useMemo(function()
		if buttons then
			return buttons[#buttons], buttons[#buttons - 1]
		end
		return nil, nil
	end, { buttons })

	local onRegularActivated = React.useCallback(function()
		if ref.current then
			return
		end
		onTileActivated()
	end, { onTileActivated })

	local onHoldDetected = React.useCallback(function()
		if v and v.onActivated then
			v.onActivated()
		end
	end, { v })

	local callback = React.useCallback(function()
		if v2 and v2.onActivated then
			v2.onActivated()
		end
	end, { v2 })

	local v3, v4 = React.useMemo(function()
		local focusEventName = if v2 then v2.focusEventName else nil

		if focusEventName then
			return { [config.secondary] = focusEventName }, {
				[focusEventName] = {
					handler = InputHandlers.onRelease(callback),
				},
			}
		end
		return {}, {}
	end, { v2, callback })

	local eventMap = ReactFocusNavigation.useEventMap(v3)

	local eventHandlerMap = ReactFocusNavigation.useEventHandlerMap(v4, eventMap)

	React.useEffect(
		function()
			if eventHandlerMap and tileRef then
				eventHandlerMap(tileRef.current)
			end
			return function()
				eventHandlerMap(nil)
			end
		end,
		{
			eventHandlerMap,
			tileRef,
		}
	)
	React.useEffect(function()
		if not tileRef then
			return
		end
		local current = tileRef.current
		if not current then
			return
		end
		local function clearHoldGuard() -- 1 equivalent call inferred from this helper
			if not ref.current then
				return
			end
			ref.current = false
			if props.setDisabledForHold then
				props.setDisabledForHold(false)
			end
		end
		local selectionLostConnection = current.SelectionLost:Connect(clearHoldGuard)
		local inputBeganConnection = current.InputBegan:Connect(function(input)
			local userInputType = input.UserInputType
			local isMouseButton1 = userInputType == Enum.UserInputType.MouseButton1
				or userInputType == Enum.UserInputType.Touch
			local flag = input.KeyCode == config.primary
			if input.UserInputState == Enum.UserInputState.Begin and (isMouseButton1 or flag) then
				clearHoldGuard() -- inferred equivalent call
			end
		end)
		return function()
			selectionLostConnection:Disconnect()
			inputBeganConnection:Disconnect()
		end
	end, { props.setDisabledForHold, tileRef })

	local focusEventName = v and v.focusEventName or nil
	if tileRef.current and focusEventName then
		return (React.createElement(HoldDetector, {
			guiObject = tileRef.current,
			onHoldDetected = onHoldDetected,
			onRegularActivated = onRegularActivated,
			setDisabledForHold = setDisabledForHold,
			keyCode = config.primary,
			focusNavigationEventName = focusEventName,
			disableRegularActionOnHoldIntent = props.disableRegularActionOnHoldIntent,
		}))
	end
	return nil
end

return UserTileEventHandlers