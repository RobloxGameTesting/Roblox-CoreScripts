local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local createCurrentTimeSignal = require(parent.SignalsUtils).createCurrentTimeSignal

local getUserSendEligibilityStatus = require(AppChat.Utils.getUserSendEligibilityStatus)

local function areResultsEqual(a, b): boolean
	return a.isEligible == b.isEligible and a.isLoading == b.isLoading
end

local function useExternalChatUserEligibility(p)
	local currentTimeSignal = React.useMemo(function()
		return createCurrentTimeSignal(1)
	end, {})

	local computed = React.useMemo(function()
		return Signals.createComputed(function(scope)
			if not p.isActive then
				return { isEligible = false, isLoading = true }
			end

			local userSendEligibilityStatus = getUserSendEligibilityStatus({
				currentTimestamp = currentTimeSignal(scope),
				isAvailable = true,
				scope = scope,
			})
			return {
				isEligible = userSendEligibilityStatus == "eligible",
				isLoading = userSendEligibilityStatus == "loading",
			}
		end, areResultsEqual)
	end, { currentTimeSignal, p.isActive })

	return SignalsReact.useSignalState(computed)
end

return useExternalChatUserEligibility