local SocialExperienceJoin = script:FindFirstAncestor("SocialExperienceJoin")
local parent = SocialExperienceJoin.Parent

local GameDetailRodux = require(parent.GameDetailRodux)
local React = require(parent.React)
local RoactServiceTags = require(parent.RoactServiceTags)
local RoactUtils = require(parent.RoactUtils)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local SignalsReact = require(parent.SignalsReact)

local NetworkingGames = require(SocialExperienceJoin.Networking.NetworkingGames)
local JoinCardCacheStore = require(SocialExperienceJoin.Stores.JoinCardCacheStore)

local DiscoveryTypes = require(parent.DiscoveryTypes)
local PlayabilityStatusEnum = DiscoveryTypes.PlayabilityStatusEnum

local FetchUserSettingsAndOptions = GameDetailRodux.FetchUserSettingsAndOptions
local ApiFetchAgeRecommendations = GameDetailRodux.AgeRecommendations.ApiFetchAgeRecommendations

local RoactNetworking = RoactServiceTags.RoactNetworking
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useRoactService = RobloxAppHooks.useRoactService
local useSignalState = SignalsReact.useSignalState

local FFlagLuaAppPlayButtonAmpAgeCheckFlow = require(parent.SharedFlags).FFlagLuaAppPlayButtonAmpAgeCheckFlow
local FFlagLuaAppPlayButtonWizardCloseDelay = require(parent.SharedFlags).FFlagLuaAppPlayButtonWizardCloseDelay
local FIntLuaAppPlayButtonWizardCloseDelayMs = require(parent.SharedFlags).FIntLuaAppPlayButtonWizardCloseDelayMs

local FStringLuaAppPlayButtonAgeCheckAmpFeatureName = require(parent.SharedFlags).FStringLuaAppPlayButtonAgeCheckAmpFeatureName

local FStringLuaAppPlayButtonAgeCheckAmpNameSpace = require(parent.SharedFlags).FStringLuaAppPlayButtonAgeCheckAmpNameSpace

local AmpUpsell = require(parent.AmpUpsell)
local OpenAmpWizardContainer = AmpUpsell.OpenAmpWizardContainer
local AccessResponseEnum = AmpUpsell.AmpEnums.AccessResponseEnum

local delayedAmpWizardCompletionCallbackOverride = require(parent.GamePlayButton).delayedAmpWizardCompletionCallbackOverride

local text = game:DefineFastString(
	"LuaAppUpsellMaturityRatingToSettingMapping",
	"mild=NinePlus,moderate=ThirteenPlus,restricted=SeventeenPlus,unrated=ThirteenPlus"
)

local userSettings = {}

local function parseContentMaturityMapping(text: string)
	local parts = {}
	if text == "" then
		return parts
	end
	for _, text2 in string.split(text, ",") do
		local parts2 = string.split(text2, "=")
		if #parts2 == 2 and parts2[1] ~= "" and parts2[2] ~= "" then
			parts[parts2[1]] = parts2[2]
		end
	end
	return parts
end

local contentMaturityMapping = parseContentMaturityMapping(text)

local function parentalControlsRequiresAgeCheck(signalState, key: string?): boolean
	if not signalState or not key then
		return false
	end
	local contentAgeRestriction = signalState.contentAgeRestriction
	if not contentAgeRestriction or not contentAgeRestriction.options then
		return false
	end
	local optionValue = contentMaturityMapping[key]
	if not optionValue then
		return false
	end
	for _, option in contentAgeRestriction.options do
		if option and option.option and option.option.optionValue == optionValue then
			return option.requirement == "ContentAgeRestrictionVerification"
		end
	end
	return false
end

local _ = {
	Success = "Success",
	Cancelled = "Cancelled",
	Error = "Error",
}

local function useAgeCheckUpsellState(kind: string, callback)
	local dispatch = useDispatch()
	local roactService = useRoactService(RoactNetworking)

	local playabilityChecked, setPlayabilityChecked = React.useState(false)
	local state, setState = React.useState(false)

	local joinCardCacheStore = JoinCardCacheStore.get()
	local signalState = useSignalState(joinCardCacheStore.getPlayabilityEntries)
	local signalState2 = useSignalState(joinCardCacheStore.getUserSettings)
	local v = if kind ~= "" then signalState[kind] else nil

	local ref = React.useRef(v ~= nil)

	local result = useSelector(function(p)
		local ageRecommendation = p.AgeRecommendations and p.AgeRecommendations[kind]
		if ageRecommendation and ageRecommendation.summary and ageRecommendation.summary.ageRecommendation then
			return ageRecommendation.summary.ageRecommendation.contentMaturity
		end
		return nil
	end)

	React.useEffect(function()
		if kind == "" then
			setPlayabilityChecked(true)
			setState(false)
			return
		end

		local playabilityEntry = joinCardCacheStore.getPlayabilityEntries(false)[kind]
		if playabilityEntry ~= nil then
			setPlayabilityChecked(true)
			setState(joinCardCacheStore.getUserSettings(false) ~= nil)
			return
		end

		setState(false)
		setPlayabilityChecked(false)

		dispatch(NetworkingGames.GetExperiencesPlayabilityStatus.API({ kind }))
			:andThen(function(p)
				local v = p.responseBody and p.responseBody[1]
				if v then
					joinCardCacheStore.setPlayabilityEntry(kind, v)
				end
			end)
			:catch(function() end)
			:finally(function()
				setPlayabilityChecked(true)
			end)
	end, { dispatch, kind, joinCardCacheStore })

	React.useEffect(function()
		if kind == "" then
			return
		end
		if (v and v.playabilityStatus) ~= PlayabilityStatusEnum.ContextualPlayabilityAgeRecommendationParentalControls then
			return
		end

		dispatch(ApiFetchAgeRecommendations.Fetch(roactService, kind)):catch(function() end):finally(function()
			setState(true)
		end)
	end, { dispatch, roactService, kind, v })

	React.useEffect(function()
		if kind == "" then
			return
		end
		if (v and v.playabilityStatus) ~= PlayabilityStatusEnum.ContextualPlayabilityAgeRecommendationParentalControls then
			return
		end
		if joinCardCacheStore.getUserSettings(false) ~= nil then
			return
		end
		FetchUserSettingsAndOptions(roactService):andThen(function(userSettings)
			joinCardCacheStore.setUserSettings(userSettings)
		end):catch(function()
			joinCardCacheStore.setUserSettings(userSettings)
		end)
	end, { roactService, kind, v, joinCardCacheStore })

	local v2 = v ~= nil
		and v.playabilityStatus == PlayabilityStatusEnum.ContextualPlayabilityAgeRecommendationParentalControls
		and parentalControlsRequiresAgeCheck(signalState2, result)

	local ageCheckRequired = false
	if v ~= nil then
		ageCheckRequired = true
		if v.playabilityStatus ~= PlayabilityStatusEnum.ContextualPlayabilityUnverifiedSeventeenPlusUser then
			ageCheckRequired = FFlagLuaAppPlayButtonAmpAgeCheckFlow
				and v.playabilityStatus == PlayabilityStatusEnum.ContextualPlayabilityAgeCheckRequired
				or v2
		end
	end

	local refetchPlayability = React.useCallback(function()
		if kind == "" then
			return
		end
		dispatch(NetworkingGames.GetExperiencesPlayabilityStatus.API({ kind }))
			:andThen(function(p)
				local v = p.responseBody and p.responseBody[1]
				if v then
					joinCardCacheStore.setPlayabilityEntry(kind, v)
				end
			end)
			:catch(function()
				joinCardCacheStore.clearPlayabilityEntry(kind)
			end)
		FetchUserSettingsAndOptions(roactService):andThen(function(userSettings)
			joinCardCacheStore.setUserSettings(userSettings)
		end):catch(function()
			joinCardCacheStore.setUserSettings(userSettings)
		end)
	end, { dispatch, roactService, kind, joinCardCacheStore })

	local joinAgeCheckUpsellFlow = React.useCallback(function()
		local function onAmpWizardCompletion(p: string?, _)
			local text = p == AccessResponseEnum.Granted and "Success"
				or p == AccessResponseEnum.Error and "Error"
				or "Cancelled"

			if text == "Success" then
				refetchPlayability()
			end
			if callback then
				callback(text)
			end
		end
		dispatch(
			OpenAmpWizardContainer(
				FStringLuaAppPlayButtonAgeCheckAmpFeatureName,
				onAmpWizardCompletion,
				nil,
				"joinCardAgeCheckRequired",
				nil,
				FStringLuaAppPlayButtonAgeCheckAmpNameSpace,
				nil,
				nil,
				if FFlagLuaAppPlayButtonWizardCloseDelay then delayedAmpWizardCompletionCallbackOverride(
					onAmpWizardCompletion,
					FIntLuaAppPlayButtonWizardCloseDelayMs
				) else nil
			)
		)
	end, { dispatch, refetchPlayability, callback })

	local pendingParentalControlsResolution = v ~= nil
		and v.playabilityStatus == PlayabilityStatusEnum.ContextualPlayabilityAgeRecommendationParentalControls
		and (signalState2 == nil or result == nil and not state)

	local playabilityStatus = if v then v.playabilityStatus else nil

	return React.useMemo(
		function()
			return {
				cachedPlayabilityStatus = playabilityStatus,
				playabilityChecked = playabilityChecked,
				pendingParentalControlsResolution = pendingParentalControlsResolution,
				ageCheckRequired = ageCheckRequired,
				playabilityFromCache = ref.current,
				joinAgeCheckUpsellFlow = joinAgeCheckUpsellFlow,
				refetchPlayability = refetchPlayability,
			}
		end,
		{
			playabilityStatus,
			playabilityChecked,
			pendingParentalControlsResolution,
			ageCheckRequired,
			joinAgeCheckUpsellFlow,
			refetchPlayability,
		}
	)
end

return useAgeCheckUpsellState