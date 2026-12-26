local IAPExperience = script:FindFirstAncestor("IAPExperience")
local parent = IAPExperience.Parent

local React = require(parent.React)
local AccountSettingsEntryPoints = require(parent.AccountSettingsEntryPoints)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local getAppContext = require(IAPExperience.Utility.getAppContext)

local FFlagPurchasePromptVLOPUpsellSettingsEntryPoint = require(IAPExperience.Flags.FFlagPurchasePromptVLOPUpsellSettingsEntryPoint)

local FFlagPurchasePromptVLOPAppUpsellSettingsEntryPoint = require(IAPExperience.Flags.FFlagPurchasePromptVLOPAppUpsellSettingsEntryPoint)
local ManageRecommendationsInputOwner = require(script.Parent.ManageRecommendationsInputOwner)
local ManageRecommendationsMenuView = require(script.Parent.ManageRecommendationsMenuView)
local ManageRecommendationsSurfaceKey = require(script.Parent.ManageRecommendationsSurfaceKey)

local function getVisibleSurfaceKey(flag: boolean?)
	if getAppContext() == "IN_EXPERIENCE" then
		if not FFlagPurchasePromptVLOPUpsellSettingsEntryPoint then
			return nil
		end
		if UniversalAppPolicy.getAppFeaturePolicies().getShowInContextPersonalizedRecommendationsInExperienceBuyRobux() then
			return ManageRecommendationsSurfaceKey.InExperience
		end
		return nil
	end
	local appFeaturePolicies = UniversalAppPolicy.getAppFeaturePolicies()
	if flag then
		if appFeaturePolicies.getShowInContextPersonalizedRecommendationsMarketplaceBuyRobux() then
			return ManageRecommendationsSurfaceKey.Marketplace
		end
		return nil
	end
	if appFeaturePolicies.getShowInContextPersonalizedRecommendationsExperienceDetailsBuyRobux() then
		return ManageRecommendationsSurfaceKey.ExperienceDetails
	end
	return nil
end

local function useManageRecommendationsMenuViewModel(flag: boolean?)
	local surfaceKey = if FFlagPurchasePromptVLOPAppUpsellSettingsEntryPoint then React.useMemo(function()
			return getVisibleSurfaceKey(flag)
		end, { flag })
		elseif React.useMemo(function()
			return getAppContext() == "IN_EXPERIENCE"
				and UniversalAppPolicy.getAppFeaturePolicies().getShowInContextPersonalizedRecommendationsInExperienceBuyRobux()
		end, {})
		then ManageRecommendationsSurfaceKey.InExperience
		else nil

	local flag2 = surfaceKey ~= nil

	local localization = useLocalization({
		label = flag2 and "Feature.BuyRobux.Action.ContentPersonalization" or nil,
	})
	local isOpen, setIsOpen = React.useState(false)
	local state, setState = React.useState(false)
	local v = isOpen or state

	React.useEffect(function()
		ManageRecommendationsInputOwner.setActive(v)
	end, { v })

	React.useEffect(function()
		return ManageRecommendationsInputOwner.reset
	end, {})

	local onTriggerActivated = React.useCallback(function()
		setIsOpen(function(flag)
			return not flag
		end)
	end, {})

	local onDismiss = React.useCallback(function()
		setIsOpen(false)
	end, {})

	local onItemActivated = React.useCallback(function()
		setIsOpen(false)

		setState(true)
		AccountSettingsEntryPoints.openAccountSettings(AccountSettingsEntryPoints.Page.PersonalizedRecommendations, {
			surfaceKey = surfaceKey,
			onClosed = function()
				setState(false)
			end,
		})
	end, { surfaceKey })

	if not flag2 then
		return nil
	end

	return {
		viewProps = {
			label = localization.label or "",
			isOpen = isOpen,
			onTriggerActivated = onTriggerActivated,
			onDismiss = onDismiss,
			onItemActivated = onItemActivated,
			triggerRef = ManageRecommendationsInputOwner.setTrigger,
		},
		isActive = v,
	}
end

return useManageRecommendationsMenuViewModel