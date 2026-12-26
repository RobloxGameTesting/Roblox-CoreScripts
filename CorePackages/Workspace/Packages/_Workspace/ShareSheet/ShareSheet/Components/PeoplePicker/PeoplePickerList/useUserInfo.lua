local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local UserProfile = require(parent.DataHydration.UserProfile)

local signal = Signals.createSignal(nil)

local function useUserInfo(value: string?)
	local fetchUserInfo = React.useMemo(function()
		if value == nil then
			return nil
		end

		return UserProfile.getAndFetchUserInfo(value)
	end, { value or "" })

	local signalState = SignalsReact.useSignalState(if fetchUserInfo ~= nil then fetchUserInfo.info else signal)
	local signalState2 = SignalsReact.useSignalState(if fetchUserInfo ~= nil then fetchUserInfo.status else signal)

	if value == nil then
		return nil
	end

	return {
		displayName = if signalState ~= nil then signalState.displayName else "",
		username = if signalState ~= nil then signalState.username else "",
		isLoading = signalState2 == "NotReady",
	}
end

return { useUserInfo = useUserInfo }