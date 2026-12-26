local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent

local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local HoldToPlay = require(parent.HoldToPlay)
local AppShortcutBarContext = require(parent.AppShortcutBar).AppShortcutBarContext

local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local ButtonHoldStateEnum = FocusNavigationUtils.ButtonHoldStateEnum
local useButtonHold = FocusNavigationUtils.useButtonHold
local Constants = HoldToPlay.Constants

local function GamepadJoinFocusBehavior(data)
	local focusedGuiObject = ReactFocusNavigation.useFocusedGuiObject()

	local ref = React.useRef(data.joinExperience)
	ref.current = data.joinExperience

	local buttonHold = useButtonHold(Constants.SIGNAL_HOLD_INTENT_SECONDS, Constants.SIGNAL_HOLD_COMPLETE_SECONDS)

	local dispatchButtonHoldStarted = AppShortcutBarContext.useDispatchButtonHoldStarted()
	local dispatchButtonHoldEnded = AppShortcutBarContext.useDispatchButtonHoldEnded()

	local ref2 = React.useRef(false)
	local flag = buttonHold.holdState == ButtonHoldStateEnum.HOLDING
		or buttonHold.holdState == ButtonHoldStateEnum.JUST_PRESSED
		or buttonHold.holdState == ButtonHoldStateEnum.COMPLETED

	React.useEffect(
		function()
			if not ref2.current and flag then
				ref2.current = true
				dispatchButtonHoldStarted(FocusNavigationEventNameEnum.HoldToJoinFriend, buttonHold.holdProgress)
			elseif ref2.current and not flag then
				dispatchButtonHoldEnded(FocusNavigationEventNameEnum.HoldToJoinFriend)
				ref2.current = false
			end
		end,
		{
			flag,
			buttonHold.holdProgress,
			dispatchButtonHoldStarted,
			dispatchButtonHoldEnded,
		}
	)

	local ref3 = React.useRef(false)
	React.useEffect(function()
		if buttonHold.holdState ~= ButtonHoldStateEnum.COMPLETED then
			ref3.current = false
			return
		end
		if ref3.current then
			return
		end
		ref3.current = true
		ref.current()
		if buttonHold.cancelHold then
			buttonHold.cancelHold()
		end
	end, { buttonHold.holdState, buttonHold.cancelHold })

	local result = React.useMemo(function()
		return { [Enum.KeyCode.ButtonA] = FocusNavigationEventNameEnum.HoldToJoinFriend }
	end, {})

	local result2 = React.useMemo(function()
		return {
			[FocusNavigationEventNameEnum.HoldToJoinFriend] = { handler = buttonHold.eventHandler },
		}
	end, { buttonHold.eventHandler })

	local eventMap = ReactFocusNavigation.useEventMap(result)

	local eventHandlerMap = ReactFocusNavigation.useEventHandlerMap(result2, eventMap)

	React.useEffect(function()
		if not eventHandlerMap then
			return
		end
		local current = data.tileRef.current
		local current2 = if data.cardRef then data.cardRef.current else nil
		local currentFocusedGuiObject
		if focusedGuiObject then
			local v = current and (focusedGuiObject == current or focusedGuiObject:IsDescendantOf(current))
			local v2 = current2 and (focusedGuiObject == current2 or focusedGuiObject:IsDescendantOf(current2))
			if v or v2 then
				currentFocusedGuiObject = focusedGuiObject
			end
		end
		eventHandlerMap(currentFocusedGuiObject)
		return function()
			eventHandlerMap(nil)
		end
	end, { eventHandlerMap, data.tileRef, data.cardRef, focusedGuiObject })

	return nil
end

return GamepadJoinFocusBehavior