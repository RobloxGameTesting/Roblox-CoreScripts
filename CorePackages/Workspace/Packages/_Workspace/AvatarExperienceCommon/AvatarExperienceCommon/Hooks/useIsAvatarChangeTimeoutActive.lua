local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local React = require(parent.React)
local useSignalState = require(parent.SignalsReact).useSignalState

local getTimeoutStatusStore = require(AvatarExperienceCommon.Stores.TimeoutStatusStore.getTimeoutStatusStore)
local getTimeoutEndTime = require(AvatarExperienceCommon.Utils.getTimeoutEndTime)

local function getEndTimestampMillis(timeoutEndTime: string?) -- 1 equivalent call inferred from this helper
	if not timeoutEndTime then
		return nil
	end

	local success, result = pcall(function()
		return DateTime.fromIsoDate(timeoutEndTime)
	end)

	return if success and result then result.UnixTimestampMillis else nil
end

local function useIsAvatarChangeTimeoutActive(): boolean
	local timeoutStatusStore = getTimeoutStatusStore()
	local signalState = useSignalState(timeoutStatusStore.getStatus)

	local endTimestampMillis = getEndTimestampMillis(getTimeoutEndTime( -- inferred equivalent call
		if signalState.details then signalState.details.endDate else nil,
		if signalState.timeoutAction then signalState.timeoutAction.endTime else nil
	))

	local flag = endTimestampMillis == nil or endTimestampMillis > DateTime.now().UnixTimestampMillis
	local state, setState = React.useState(0)

	React.useEffect(function()
		if not flag or endTimestampMillis == nil then
			return nil
		end

		local thread = task.delay((endTimestampMillis - DateTime.now().UnixTimestampMillis) / 1000, function()
			setState(function(x)
				return x + 1
			end)
		end)

		return function()
			task.cancel(thread)
		end
	end, { endTimestampMillis, flag, state })

	return flag
end

return useIsAvatarChangeTimeoutActive