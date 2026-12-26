local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local Signals = require(parent.Signals)

local SharedFlags = require(parent.SharedFlags)
local FFlagMomentsComments = SharedFlags.FFlagMomentsComments
local FFlagMomentsCommentsIxpEnabled = SharedFlags.FFlagMomentsCommentsIxpEnabled
local FFlagAXAvatarMomentsCreation = SharedFlags.FFlagAXAvatarMomentsCreation
local FFlagDebugForceEnableMoments = require(MomentsCommon.Flags.FFlagDebugForceEnableMoments)
local FFlagMomentsParentTimeLimit = require(MomentsCommon.Flags.FFlagMomentsParentTimeLimit)
local GetFIntMomentsNonInfiniteScrollLimit = require(MomentsCommon.Flags.GetFIntMomentsNonInfiniteScrollLimit)

local createComputed = Signals.createComputed

local GetAppPolicyStore = require(parent.UniversalAppPolicy).GetAppPolicyStore

local function createMomentsCapabilities()
	local fIntMomentsNonInfiniteScrollLimit = math.max(1, GetFIntMomentsNonInfiniteScrollLimit())

	local function policyCapability(p: string) -- 10 equivalent calls inferred from this helper
		return createComputed(function(p2): boolean
			if FFlagDebugForceEnableMoments then
				return true
			end
			local appPolicy = GetAppPolicyStore(false).getAppPolicy(p2)
			return table.find(appPolicy.getMomentsFeatureList(), p) ~= nil
		end)
	end

	local getHasMomentsAccess = policyCapability("moments_access") -- inferred equivalent call
	local getIsInfluencerContentEnabled = policyCapability("influencer_content") -- inferred equivalent call
	local getCanCreateMoments = policyCapability("moments_creation") -- inferred equivalent call

	local getCanCreateAvatarMoments
	if FFlagAXAvatarMomentsCreation then
		getCanCreateAvatarMoments = policyCapability("avatar_creation") -- inferred equivalent call
	end

	local getIsAutoPlayEnabled = policyCapability("auto_play") -- inferred equivalent call
	local getIsEngagementMetricsEnabled = policyCapability("engagement_metrics") -- inferred equivalent call
	local getCanReactToMoments = policyCapability("moments_react") -- inferred equivalent call
	local v = FFlagMomentsComments or FFlagMomentsCommentsIxpEnabled
	local getCanReadComments = if v then policyCapability("comments_read") else nil -- inferred equivalent call
	local getCanWriteComments = if v then policyCapability("comments_write") else nil -- inferred equivalent call
	local getCanReactToComments = if v then policyCapability("comments_react") else nil -- inferred equivalent call

	local computed = createComputed(
		function(p)
			local appPolicy = GetAppPolicyStore(false).getAppPolicy(p)
			return appPolicy.getShowInContextPersonalizedRecommendationsMomentsFeed()
		end
	)

	local computed2 = createComputed(function(p): boolean
		if FFlagDebugForceEnableMoments then
			return true
		end
		local appPolicy = GetAppPolicyStore(false).getAppPolicy(p)
		local momentsFeatureList = appPolicy.getMomentsFeatureList()

		if next(momentsFeatureList) == nil then
			return true
		end
		return table.find(momentsFeatureList, "infinite_scroll") ~= nil
	end)

	local computed3 = createComputed(function(_)
		return fIntMomentsNonInfiniteScrollLimit
	end)

	local computed4 = if FFlagMomentsParentTimeLimit
		then createComputed(function(p): boolean
			if require(MomentsCommon.Flags.FFlagDebugForceMomentsDailyLimit) then
				return true
			end
			local appPolicy = GetAppPolicyStore(false).getAppPolicy(p)
			return table.find(appPolicy.getMomentsFeatureList(), "moments_daily_limit") ~= nil
		end)
		else nil

	return {
		getHasMomentsAccess = getHasMomentsAccess,
		getIsInfluencerContentEnabled = getIsInfluencerContentEnabled,
		getCanCreateMoments = getCanCreateMoments,
		getCanCreateAvatarMoments = getCanCreateAvatarMoments,
		getIsAutoPlayEnabled = getIsAutoPlayEnabled,
		getIsEngagementMetricsEnabled = getIsEngagementMetricsEnabled,
		getCanReactToMoments = getCanReactToMoments,
		getCanReadComments = getCanReadComments,
		getCanWriteComments = getCanWriteComments,
		getCanReactToComments = getCanReactToComments,
		getCanShowPersonalizedRecommendationsEntryPoint = computed,
		getIsInfiniteScrollEnabled = computed2,
		getMaxMomentsBeforeEndState = computed3,
		getHasDailyLimit = computed4,
	}
end

return createMomentsCapabilities