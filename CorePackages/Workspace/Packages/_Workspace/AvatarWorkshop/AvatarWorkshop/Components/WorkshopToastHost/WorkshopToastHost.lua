local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local useSignalState = SignalsReact.useSignalState

local WorkshopToast = require(AvatarWorkshop.Components.WorkshopToast.WorkshopToast)
local getToastStore = require(AvatarWorkshop.Stores.Getters.getToastStore)

local function WorkshopToastHost()
	local signalState = useSignalState(getToastStore)
	local signalState2 = useSignalState(signalState.getToast)
	local signalState3 = useSignalState(signalState.getToastId)

	local expire = signalState.expire
	local onDismiss = React.useCallback(function()
		if signalState3 then
			expire(signalState3)
		end
	end, { expire, signalState3 })

	React.useEffect(function()
		return function()
			local toastId = signalState.getToastId(false)
			if toastId then
				signalState.expire(toastId)
			end
		end
	end, { signalState })

	if signalState2 == nil or signalState3 == nil then
		return nil
	end
	return React.createElement(WorkshopToast, {
		key = signalState3,
		title = signalState2.title,
		actions = signalState2.actions,
		onDismiss = onDismiss,
		testId = signalState2.testId,
	})
end

return WorkshopToastHost