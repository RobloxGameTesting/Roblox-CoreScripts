local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local React = require(parent.React)
local RobloxSubscriptionPurchaseApp = require(parent.RobloxSubscriptionPurchaseApp)
local getAppFeaturePolicies = require(parent.UniversalAppPolicy).getAppFeaturePolicies
local SignalsReact = require(parent.SignalsReact)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local Types = require(AvatarExperienceInspectAndBuy.Types)
local PriceStatus = require(AvatarExperienceInspectAndBuy.Enums.PriceStatus)
local getPriceStatus = require(AvatarExperienceInspectAndBuy.Utils.getPriceStatus)

local FFlagEnablePlusReferralEntrypointTelemetry = require(parent.SharedFlags).FFlagEnablePlusReferralEntrypointTelemetry

local function useRobloxPlusUpsell(p)
	local signalState = SignalsReact.useSignalState(
		RobloxSubscriptionPurchaseApp.RobloxSubscriptionSignals.get().getHasRobloxSubscription
	)
	local localization = useLocalization({ getRobloxPlus = "Feature.RobloxSubscription.Title.GetBlackbird" })

	local onActivated = React.useCallback(function()
		RobloxSubscriptionPurchaseApp.initiateRobloxSubscriptionPurchase(
			nil,
			nil,
			nil,
			RobloxSubscriptionPurchaseApp.SurfaceName.AvatarSpawnEffects,
			RobloxSubscriptionPurchaseApp.SurfaceContext.InGame,
			nil,
			if FFlagEnablePlusReferralEntrypointTelemetry then {
				entrypoint = RobloxSubscriptionPurchaseApp.Entrypoint.InspectAndBuy,
			} else nil
		)
	end, {})

	return React.useMemo(function()
		if
			not p
			or not p.isPlusExclusive
			or getPriceStatus(p) == PriceStatus.Owned
			or signalState
			or getAppFeaturePolicies().getDisableBlackbirdEntrypoints()
		then
			return nil
		end
		return {
			text = localization.getRobloxPlus,
			onActivated = onActivated,
		}
	end, { p, signalState, localization, onActivated })
end

return useRobloxPlusUpsell