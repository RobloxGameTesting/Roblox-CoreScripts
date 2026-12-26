local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local MomentContext = require(Moments.Components.Feed.Items.Moment.MomentContext)

local useSignalState = SignalsReact.useSignalState

local function useIsPlaying()
	local moment = MomentContext.useMoment()
	local controller = moment.controller

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			if controller == nil then
				return false
			end
			return controller.getState(p).isPlaying
		end)
	end, { controller })

	return useSignalState(computed)
end

return useIsPlaying