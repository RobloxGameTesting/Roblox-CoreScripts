local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent

local SharedFlags = require(parent.SharedFlags)
local AppSplitView = require(parent.AppSplitView)

local SplitPaneSlot = AppSplitView.Enums.SplitPaneSlot

local FFlagSplitPaneExperimentVariants = SharedFlags.FFlagSplitPaneExperimentVariants
local FFlagSplitPaneVariantDefaultCollapsed = SharedFlags.FFlagSplitPaneVariantDefaultCollapsed
local FFlagSplitPaneVariantAvatarOnHomeOnly = SharedFlags.FFlagSplitPaneVariantAvatarOnHomeOnly
local FFlagSplitPaneVariantCollapsedAutoOpen = SharedFlags.FFlagSplitPaneVariantCollapsedAutoOpen
local FFlagSplitPaneAvatarOnlyAlwaysExpanded = SharedFlags.FFlagSplitPaneAvatarOnlyAlwaysExpanded

local v = {
	name = "DefaultOpen",
	defaultOpen = true,
	autoExpandOnSupportOpen = true,
	avatarOnHome = true,
	supportSlotEligible = true,
	profileSupportSlotEligibleWhenCollapsed = true,
	educationModal = true,
}

local v2 = {
	name = "DefaultCollapsed",
	defaultOpen = false,
	autoExpandOnSupportOpen = false,
	avatarOnHome = true,
	supportSlotEligible = true,
	profileSupportSlotEligibleWhenCollapsed = false,
	educationModal = true,
}

local v3 = {
	name = "AvatarOnHomeOnly",
	defaultOpen = true,
	autoExpandOnSupportOpen = true,
	avatarOnHome = true,
	supportSlotEligible = false,
	profileSupportSlotEligibleWhenCollapsed = true,
	educationModal = true,
}

local v4 = {
	name = "CollapsedAutoOpen",
	defaultOpen = false,
	autoExpandOnSupportOpen = true,
	avatarOnHome = false,
	supportSlotEligible = true,
	profileSupportSlotEligibleWhenCollapsed = true,
	educationModal = false,
}

local variantConfigs = { v, v2, v3, v4 }

local flag = false
local variantConfig = v

local function resolveVariant() -- 1 equivalent call inferred from this helper
	local variant = v
	if FFlagSplitPaneVariantCollapsedAutoOpen then
		variant = v4
	elseif FFlagSplitPaneVariantAvatarOnHomeOnly then
		variant = v3
	elseif FFlagSplitPaneVariantDefaultCollapsed then
		variant = v2
	end
	flag = true
	variantConfig = variant
	return variant
end

local function getVariantConfig() -- 12 equivalent calls inferred from this helper
	if not flag then
		resolveVariant() -- inferred equivalent call
	end
	return variantConfig
end

local function isPaneCollapsedByDefault(): boolean -- 1 equivalent call inferred from this helper
	return not getVariantConfig().defaultOpen -- inferred equivalent call
end

local function shouldAutoExpandOnSupportOpen() -- 1 equivalent call inferred from this helper
	return getVariantConfig().autoExpandOnSupportOpen -- inferred equivalent call
end

local function isSupportPaneAlwaysExpanded(): boolean
	return not getVariantConfig().supportSlotEligible -- inferred equivalent call
end

local function shouldCollapseOnSupportClose(): boolean
	return not getVariantConfig().avatarOnHome -- inferred equivalent call
end

local function shouldShowAvatarOnHome()
	return getVariantConfig().avatarOnHome -- inferred equivalent call
end

local function isEducationModalEnabled()
	return getVariantConfig().educationModal -- inferred equivalent call
end

local function getGameDetailsSplitPaneEligibility()
	if FFlagSplitPaneExperimentVariants and not getVariantConfig().supportSlotEligible then -- inferred equivalent call
		return nil
	end
	return SplitPaneSlot.Support
end

local function getProfileSplitPaneEligibility(p: string?) -- 1 equivalent call inferred from this helper
	if FFlagSplitPaneExperimentVariants then
		local variantConfig = getVariantConfig() -- inferred equivalent call
		if not variantConfig.supportSlotEligible then
			return nil
		end

		if
			p == AppSplitView.Enums.SupportPaneMode.Collapsed
			and not variantConfig.profileSupportSlotEligibleWhenCollapsed
		then
			return nil
		end
	end
	return SplitPaneSlot.Support
end

local function getProfileRoutePresentation(p: string?)
	if not FFlagSplitPaneExperimentVariants then
		return {
			splitPaneEligibility = if p ~= nil then SplitPaneSlot.Support else nil,
			rendersOverlay = p == nil,
			rendersAboveSplitPane = false,
		}
	end

	local profileSplitPaneEligibility = if p ~= nil then getProfileSplitPaneEligibility(p) else nil -- inferred equivalent call

	local flag = profileSplitPaneEligibility ~= nil
	local rendersOverlay = not flag and (p == nil or isPaneCollapsedByDefault() and not shouldAutoExpandOnSupportOpen()) -- inferred equivalent call
	return {
		splitPaneEligibility = profileSplitPaneEligibility,
		rendersOverlay = rendersOverlay,
		rendersAboveSplitPane = not flag and not rendersOverlay,
	}
end

local function getExperienceDetailSplitPaneEligibility()
	if
		FFlagSplitPaneExperimentVariants
		and not FFlagSplitPaneAvatarOnlyAlwaysExpanded
		and not getVariantConfig().supportSlotEligible -- inferred equivalent call
	then
		return nil
	end
	return SplitPaneSlot.Support
end

local function getDevStoreSeeAllSplitPaneEligibility()
	if FFlagSplitPaneExperimentVariants and not getVariantConfig().supportSlotEligible then -- inferred equivalent call
		return nil
	end
	return SplitPaneSlot.Support
end

local function getBadgesSeeAllSplitPaneEligibility()
	if FFlagSplitPaneExperimentVariants and not getVariantConfig().supportSlotEligible then -- inferred equivalent call
		return nil
	end
	return SplitPaneSlot.Support
end

local function getLeaderboardSeeAllSplitPaneEligibility()
	if FFlagSplitPaneExperimentVariants and not getVariantConfig().supportSlotEligible then -- inferred equivalent call
		return nil
	end
	return SplitPaneSlot.Support
end

return {
	getVariantConfig = getVariantConfig,
	isPaneCollapsedByDefault = isPaneCollapsedByDefault,
	shouldAutoExpandOnSupportOpen = shouldAutoExpandOnSupportOpen,
	isSupportPaneAlwaysExpanded = isSupportPaneAlwaysExpanded,
	shouldCollapseOnSupportClose = shouldCollapseOnSupportClose,
	shouldShowAvatarOnHome = shouldShowAvatarOnHome,
	isEducationModalEnabled = isEducationModalEnabled,
	getGameDetailsSplitPaneEligibility = getGameDetailsSplitPaneEligibility,
	getProfileSplitPaneEligibility = getProfileSplitPaneEligibility,
	getProfileRoutePresentation = getProfileRoutePresentation,
	getExperienceDetailSplitPaneEligibility = getExperienceDetailSplitPaneEligibility,
	getDevStoreSeeAllSplitPaneEligibility = getDevStoreSeeAllSplitPaneEligibility,
	getBadgesSeeAllSplitPaneEligibility = getBadgesSeeAllSplitPaneEligibility,
	getLeaderboardSeeAllSplitPaneEligibility = getLeaderboardSeeAllSplitPaneEligibility,
	variantConfigs = variantConfigs,
}