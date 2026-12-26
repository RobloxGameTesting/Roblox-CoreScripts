local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local useSignalState = SignalsReact.useSignalState

local Screens = require(AvatarWorkshop.Navigation.Screens)
local Telemetry = require(AvatarWorkshop.Constants.Telemetry)
local getAvatarStateStore = require(AvatarWorkshop.Stores.Getters.getAvatarStateStore)
local sendCounter = require(AvatarWorkshop.Telemetry.sendCounter)

local function useWorkshopSessionCounters(current: string)
	local signalState = useSignalState(getAvatarStateStore)

	local ref = React.useRef(current)
	local ref2 = React.useRef(false)

	React.useEffect(function()
		sendCounter(Telemetry.Counters.Opened)
		return function()
			sendCounter(Telemetry.Counters.Closed, {
				view = if ref.current == Screens.Workshop.Customize
					then Telemetry.Views.Customize
					else Telemetry.Views.YourAvatars,

				hasUnsavedChanges = tostring(signalState.getHasChanges(false)),
			})
		end
	end, { signalState })

	React.useEffect(function()
		ref.current = current
		if current == Screens.Workshop.Customize and not ref2.current then
			ref2.current = true
			sendCounter(Telemetry.Counters.ReachedCustomize)
		end
	end, { current })
end

return useWorkshopSessionCounters