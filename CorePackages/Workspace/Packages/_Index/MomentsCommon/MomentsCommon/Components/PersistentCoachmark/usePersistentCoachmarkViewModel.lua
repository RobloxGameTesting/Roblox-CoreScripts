local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local createCoachmarkImpressionCache = require(parent3.Utils.createCoachmarkImpressionCache)
local parent4 = parent3.Parent
local React = require(parent4.React)

local function usePersistentCoachmarkViewModel(data)
	local impressionCache = data.impressionCache
	local onSessionHandled = data.onSessionHandled
	local autoDismissSeconds = data.autoDismissSeconds

	local result = React.useMemo(function(): boolean
		if data.isSessionHandled then
			return false
		end
		local value = impressionCache.getValue()
		return value >= 0 and value < data.maxImpressions
	end, {})

	local isOpen, setIsOpen = React.useState(result)
	local ref = React.useRef(false)
	local ref2 = React.useRef(nil)

	React.useEffect(function()
		if result and not ref.current then
			ref.current = true
			impressionCache.incrementValue()
			onSessionHandled()
			if data.onImpression ~= nil then
				data.onImpression()
			end
		end
	end, {})

	React.useEffect(function()
		if not isOpen or autoDismissSeconds == nil then
			return
		end

		ref2.current = task.delay(autoDismissSeconds, function()
			setIsOpen(false)
		end)

		return function()
			if ref2.current ~= nil then
				task.cancel(ref2.current)
				ref2.current = nil
			end
		end
	end, { isOpen, autoDismissSeconds })

	local onClose = React.useCallback(function()
		impressionCache.dismissValue()
		if data.onDismissed ~= nil then
			data.onDismissed()
		end
		setIsOpen(false)
	end, {})

	return {
		isOpen = isOpen,
		onClose = onClose,
	}
end

return usePersistentCoachmarkViewModel