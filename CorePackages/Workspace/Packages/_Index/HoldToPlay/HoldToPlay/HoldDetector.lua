local HoldToPlay = script:FindFirstAncestor("HoldToPlay")
local parent = HoldToPlay.Parent

local React = require(parent.React)
local useSelected = require(parent.GuiObjectUtils).useSelected
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local AppShortcutBarContext = require(parent.AppShortcutBar).AppShortcutBarContext
local useButtonHold = FocusNavigationUtils.useButtonHold
local ButtonHoldStateEnum = FocusNavigationUtils.ButtonHoldStateEnum
local Constants = require(HoldToPlay.Constants)

local function HoldDetectorForSelectedObject(data)
	local state, setState = React.useState(nil)

	local state2, setState2 = React.useState(nil)
	local v = state or data.keyCode

	local v2 = state2 or data.focusNavigationEventName

	local ref = React.useRef(false)
	local ref2 = React.useRef(false)

	local buttonHold = useButtonHold(Constants.SIGNAL_HOLD_INTENT_SECONDS, Constants.SIGNAL_HOLD_COMPLETE_SECONDS, true)
	local dispatchButtonHoldStarted = AppShortcutBarContext.useDispatchButtonHoldStarted()
	local dispatchButtonHoldEnded = AppShortcutBarContext.useDispatchButtonHoldEnded()

	local flag = buttonHold.holdState == ButtonHoldStateEnum.HOLDING
		or buttonHold.holdState == ButtonHoldStateEnum.JUST_PRESSED
		or buttonHold.holdState == ButtonHoldStateEnum.COMPLETED

	local disabledForHold = buttonHold.holdState == ButtonHoldStateEnum.HOLDING
		or buttonHold.holdState == ButtonHoldStateEnum.COMPLETED

	local disableRegularActionOnHoldIntent = data.disableRegularActionOnHoldIntent == true

	React.useEffect(
		function()
			if disableRegularActionOnHoldIntent then
				if data.setDisabledForHold then
					data.setDisabledForHold(disabledForHold)
				end
			elseif not flag and data.setDisabledForHold then
				data.setDisabledForHold(false)
			end

			return function()
				if data.setDisabledForHold and (not disableRegularActionOnHoldIntent or not disabledForHold) then
					data.setDisabledForHold(false)
				end
			end
		end,
		{
			flag,
			data.setDisabledForHold,
			if disableRegularActionOnHoldIntent then disabledForHold else false,
		}
	)

	React.useEffect(
		function()
			if not ref.current and flag then
				ref.current = true
				if data.focusNavigationEventName then
					dispatchButtonHoldStarted(data.focusNavigationEventName, buttonHold.holdProgress)
				end

				setState(data.keyCode)
				setState2(data.focusNavigationEventName)
			elseif ref.current and not flag then
				if v2 then
					dispatchButtonHoldEnded(v2)
				end
				setState(nil)
				setState2(nil)

				ref.current = false
				if ref2.current then
					ref2.current = false
				end
			end
		end,
		{
			flag,
			buttonHold.holdProgress,
			dispatchButtonHoldStarted,
			dispatchButtonHoldEnded,
			data.focusNavigationEventName,
			data.keyCode,
			v2,
			v,
		}
	)

	local flag2 = buttonHold.holdState == ButtonHoldStateEnum.COMPLETED and ref2.current == false

	React.useEffect(
		function()
			if flag2 and data.onHoldDetected then
				ref2.current = true

				if data.setDisabledForHold and not disableRegularActionOnHoldIntent then
					data.setDisabledForHold(true)
				end

				data.onHoldDetected(data.guiObject)
			end
		end,
		{
			flag2,
			data.onHoldDetected,
			data.guiObject,
			data.setDisabledForHold,
			disableRegularActionOnHoldIntent,
		}
	)

	local result = React.useMemo(function()
		if v and v2 then
			return { [v] = v2 }
		end
		return {}
	end, { v, v2 })

	local result2 = React.useMemo(function()
		if v2 then
			return {
				[v2] = { handler = buttonHold.eventHandler },
			}
		end
		return {}
	end, { buttonHold.eventHandler, v2 })

	local eventMap = ReactFocusNavigation.useEventMap(result)

	local eventHandlerMap = ReactFocusNavigation.useEventHandlerMap(result2, eventMap)

	React.useEffect(function()
		if eventHandlerMap then
			eventHandlerMap(data.guiObject)
		end
		return function()
			eventHandlerMap(nil)
		end
	end, { eventHandlerMap, data.guiObject })

	return nil
end

local function HoldDetector(props)
	local selected = useSelected({ current = props.guiObject })

	if selected then
		return React.createElement(HoldDetectorForSelectedObject, props)
	end
	return nil
end

return React.memo(HoldDetector)