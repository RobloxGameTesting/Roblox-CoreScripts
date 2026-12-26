local GamePlayButton = script:FindFirstAncestor("GamePlayButton")
local parent = GamePlayButton.Parent
local PlayButtonStates = require(GamePlayButton.PlayButtonStates)
local PlayabilityRodux = require(parent.PlayabilityRodux)
local PlayabilityStatusEnum = require(parent.DiscoveryTypes).PlayabilityStatusEnum
local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local getAppFeaturePolicies = UniversalAppPolicy.getAppFeaturePolicies
local LaunchErrorLocalizationKeys = require(parent.GameLaunch).LaunchErrorLocalizationKeys
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local GameHydrationReact = require(parent.GameHydrationReact)
local FFlagEnableGameJoinEarlyAccess = require(parent.SharedFlags).FFlagEnableGameJoinEarlyAccess
local GameProductInfoRodux = require(parent.GameProductInfoRodux)
local useGameProductInfoSelector = GameProductInfoRodux.useGameProductInfoSelector
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local useLocalization = require(parent.Localization).Hooks.useLocalization
local ExperienceDetailsNoticeType = require(parent.DiscoveryTypes).ExperienceDetailsNoticeType

local function fn(rootPlaceId, p, gameProductInfoSelector)
	if p then
		if
			rootPlaceId == nil
			or (
				p.playabilityStatus == PlayabilityStatusEnum.PurchaseRequired
				or p.playabilityStatus == PlayabilityStatusEnum.FiatPurchaseRequired
			)
				and (gameProductInfoSelector == nil or gameProductInfoSelector.isForSale == false)
		then
			return "Feature.ExperienceDetails.UnplayableError.UnplayableOther"
		end

		if p.playabilityStatus == PlayabilityStatusEnum.DeviceRestricted then
			local platformDisplayName = getAppFeaturePolicies().getPlatformDisplayName() or ""
			if platformDisplayName ~= "" then
				return
					"Feature.ExperienceDetails.UnplayableError.DeviceRestrictedCustom",
					{ device = platformDisplayName }
			end
		end

		return LaunchErrorLocalizationKeys[p.playabilityStatus]
	end

	return nil
end

local function fn2(rootPlaceId, p, gameProductInfoSelector) -- 1 equivalent call inferred from this helper
	local v, v2 = fn(rootPlaceId, p, gameProductInfoSelector)
	if v == nil then
		return nil
	end

	if v2 then
		local clone = table.clone(v2)
		clone[1] = v
		return clone
	end

	return v
end

return function(key, p: string, p2)
	local appPolicy = useAppPolicy(function(p)
		return {
			experienceDetailsNoticeType = p.getExperienceDetailsNoticeType(),
		}
	end)

	local result = useSelector(function(p)
		return p.PlayabilityStatus and p.PlayabilityStatus[key] and p.PlayabilityStatus[key].unplayableDisplayText
			or nil
	end)

	local result2 = useSelector(function(p)
		return p.GameDetails[key]
	end)
	local gameInfo = GameHydrationReact.useGameInfo(key)
	local rootPlaceId = result2 and result2.rootPlaceId or gameInfo and gameInfo.rootPlaceId or nil

	local gameProductInfoSelector = useGameProductInfoSelector(key)
	local localization = useLocalization({
		agreeToNotice = "Feature.ExperienceDetails.PlayButtonMessage.AgreeToNotice",
		unplayableOtherFallback =
			if p == PlayButtonStates.UnplayableOther then fn2(rootPlaceId, p2, gameProductInfoSelector) else nil, -- inferred equivalent call
	})

	if
		(
			p == PlayButtonStates.Playable
			or p == PlayButtonStates.PlayableWithParty
			or p == PlayButtonStates.WaitingForParty
		)
		and appPolicy.experienceDetailsNoticeType == ExperienceDetailsNoticeType.InExperiencePurchase
	then
		return localization.agreeToNotice
	end

	if
		FFlagEnableGameJoinEarlyAccess
		and p2 ~= nil
		and p2.playabilityStatus == PlayabilityStatusEnum.PlusSubscriptionRequired
	then
		return nil
	end

	if result and result ~= "" then
		return result
	end

	if p == PlayButtonStates.UnplayableOther then
		return localization.unplayableOtherFallback
	end

	return nil
end