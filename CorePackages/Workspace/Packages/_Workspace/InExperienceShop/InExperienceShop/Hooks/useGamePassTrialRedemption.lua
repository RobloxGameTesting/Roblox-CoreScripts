local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local FFlagLuaAppEnableGamePassFreeTrials = require(InExperienceShop.Flags.FFlagLuaAppEnableGamePassFreeTrials)
local FFlagEnableFreeTrialTopBarChip = require(InExperienceShop.Flags.FFlagEnableFreeTrialTopBarChip)
local getInExperienceShopStore = require(InExperienceShop.Stores.getInExperienceShopStore)
local Types = require(InExperienceShop.Types)

local function useGamePassTrialRedemption(key: string, p, p2: string?)
	local signalState = SignalsReact.useSignalState(getInExperienceShopStore)

	local isActionLoading = SignalsReact.useSignalState(function(p): boolean
		if not FFlagLuaAppEnableGamePassFreeTrials then
			return false
		end
		return signalState.getTrialRedemptionInFlight(p)[key] == true
	end)

	local isActionDisabled = SignalsReact.useSignalState(function(p): boolean
		if not FFlagLuaAppEnableGamePassFreeTrials then
			return false
		end
		return next(signalState.getTrialRedemptionInFlight(p)) ~= nil
	end)

	local onTryActivated = React.useCallback(
		function()
			if FFlagLuaAppEnableGamePassFreeTrials then
				signalState.redeemGamePassTrial(
					key,
					p,
					if FFlagEnableFreeTrialTopBarChip then p2 else nil
				)
			end
		end,
		{
			key,
			p,
			if FFlagEnableFreeTrialTopBarChip then p2 else nil,
			signalState.redeemGamePassTrial,
		}
	)

	return {
		isActionLoading = isActionLoading,
		isActionDisabled = isActionDisabled,
		onTryActivated = onTryActivated,
	}
end

return useGamePassTrialRedemption