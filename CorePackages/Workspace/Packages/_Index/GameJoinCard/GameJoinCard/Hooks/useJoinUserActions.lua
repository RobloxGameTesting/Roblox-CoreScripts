local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local DataHydration = require(parent.DataHydration)

local FFlagJoinabilityCTARefactor = require(parent.SharedFlags).FFlagJoinabilityCTARefactor

local ProfileCTAStore = DataHydration.Profile.ProfileCTAStore
local DataStatus = DataHydration.DataStatus
local useSignalState = SignalsReact.useSignalState
local createComputed = Signals.createComputed

local computed = createComputed(function()
	return nil
end)
local computed2 = createComputed(function()
	return DataStatus.NotReady
end)

local function useJoinUserActions(userId: string, flag: boolean?, p)
	local flag2 = flag == true
	local ref = React.useRef(nil)

	local joinUserActions = React.useMemo(function()
		if FFlagJoinabilityCTARefactor and userId ~= "" and flag2 then
			local getJoinUserActions = ProfileCTAStore.get().getJoinUserActions
			if getJoinUserActions then
				return getJoinUserActions(userId, true)
			end
		end
		return nil
	end, { userId, flag2, p })

	if joinUserActions then
		ref.current = {
			userId = userId,
			result = joinUserActions,
		}
	end

	local current = ref.current
	local currentJoinUserActions = joinUserActions
	if currentJoinUserActions == nil and current and current.userId == userId then
		currentJoinUserActions = current.result
	end

	local signalState = useSignalState(if currentJoinUserActions then currentJoinUserActions.data else computed)
	local signalState2 = useSignalState(if currentJoinUserActions then currentJoinUserActions.status else computed2)

	return signalState, signalState2
end

return useJoinUserActions