local SponsoredTiles = script:FindFirstAncestor("SponsoredTiles")
local parent = SponsoredTiles.Parent

local CentralOverlay = require(parent.CentralOverlay)
local Foundation = require(parent.Foundation)
local GameDetailRodux = require(parent.GameDetailRodux)
local Http = require(parent.Http)
local Loggers = require(parent.Loggers)
local Localization = require(parent.Localization)
local NavigationRodux = require(parent.NavigationRodux)
local React = require(parent.React)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local RoactServiceTags = require(parent.RoactServiceTags)
local RoactUtils = require(parent.RoactUtils)

local AppPage = RobloxAppEnums.AppPage
local CloseCentralOverlay = CentralOverlay.Thunks.CloseCentralOverlay
local Dialog = Foundation.Dialog
local View = Foundation.View
local Button = Foundation.Button
local ButtonVariant = Foundation.Enums.ButtonVariant
local NavigateDown = NavigationRodux.Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useLocalization = Localization.Hooks.useLocalization
local useRoactService = RobloxAppHooks.useRoactService
local flaggedMutedError = Loggers.flaggedMutedError
local RoactNetworking = RoactServiceTags.RoactNetworking
local ApiFetchGameDetails = GameDetailRodux.GameDetails.ApiFetchGameDetails
local RetrievalStatus = Http.Enum.RetrievalStatus
local SponsoredUserCohort = require(SponsoredTiles.Enums.SponsoredUserCohort)
local OmniRecommendationsContentType = require(parent.DiscoveryTypes).OmniRecommendationsContentType

local FStringLuaAppAdPreferencesUrl = require(parent.SharedFlags).FStringLuaAppAdPreferencesUrl
local FFlagLuaAppEnableNxMRoduxApportioning = require(parent.SharedFlags).FFlagLuaAppEnableNxMRoduxApportioning

local function useCreatorName(universeId: string)
	local dispatch = useDispatch()
	local roactService = useRoactService(RoactNetworking)

	if FFlagLuaAppEnableNxMRoduxApportioning then
		local flag = universeId ~= nil and universeId ~= ""

		local result = useSelector(function(p)
			return flag and ApiFetchGameDetails.GetFetchingStatus(p, universeId) or nil
		end)

		local result2 = useSelector(function(p)
			return flag and p.GameDetails[universeId] or nil
		end)

		React.useEffect(function()
			if flag and not result2 and result ~= RetrievalStatus.Fetching then
				dispatch(ApiFetchGameDetails.Fetch(roactService, { universeId }))
			end
		end, { flag, universeId, result2, result, dispatch, roactService })

		local name = result2 and result2.creator and result2.creator.name or nil
		return name, result
	end

	local result = useSelector(function(p)
		return universeId and ApiFetchGameDetails.GetFetchingStatus(p, universeId) or nil
	end)

	local result2 = useSelector(function(p)
		return universeId and p.GameDetails[universeId] or nil
	end)

	React.useEffect(function()
		if universeId and not result2 and result ~= RetrievalStatus.Fetching then
			dispatch(ApiFetchGameDetails.Fetch(roactService, { universeId }))
		end
	end, { universeId, result2, result, dispatch, roactService })

	local name = result2 and result2.creator and result2.creator.name or nil
	return name, result
end

local function getSponsoredDisclosureTranslationKey(sponsoredUserCohort: string?): string -- 1 equivalent call inferred from this helper
	if sponsoredUserCohort == SponsoredUserCohort.UnderEighteen then
		return "Feature.GameDetails.Message.SponsoredDisclosure.U18"
	elseif sponsoredUserCohort == SponsoredUserCohort.EighteenPlusPersonalized then
		return "Feature.GameDetails.Message.SponsoredDisclosure.O18PersonalizedNoLink"
	elseif sponsoredUserCohort == SponsoredUserCohort.EighteenPlusNonPersonalized then
		return "Feature.GameDetails.Message.SponsoredDisclosure.O18NonPersonalizedNoLink"
	end
	return "Feature.GameDetails.Message.SponsoredDisclosure.U18"
end

local function getSponsoredDisclosureNoUniverseTranslationKey(sponsoredUserCohort: string?): string -- 1 equivalent call inferred from this helper
	if sponsoredUserCohort == SponsoredUserCohort.UnderEighteen then
		return "Feature.GameDetails.Message.SponsoredDisclosureNoUniverse.U18"
	elseif sponsoredUserCohort == SponsoredUserCohort.EighteenPlusPersonalized then
		return "Feature.GameDetails.Message.SponsoredDisclosureNoUniverse.O18PersonalizedNoLink"
	elseif sponsoredUserCohort == SponsoredUserCohort.EighteenPlusNonPersonalized then
		return "Feature.GameDetails.Message.SponsoredDisclosureNoUniverse.O18NonPersonalNoLink"
	end
	return "Feature.GameDetails.Message.SponsoredDisclosureNoUniverse.U18"
end

local function resolveSponsoredDisclosure(
	payerName: string?,
	isAdLink: boolean,
	flag: boolean,
	creatorName: string?,
	sponsoredUserCohort: string?,
	localization
)
	if payerName == nil or payerName == "" then
		flaggedMutedError("WhyThisAdDisclosureError", "Missing payerName in WhyThisAdModal")
		return localization.sponsoredDisclosureError, false
	end

	local isEighteenPlusPersonalized = sponsoredUserCohort == SponsoredUserCohort.EighteenPlusPersonalized
		or sponsoredUserCohort == SponsoredUserCohort.EighteenPlusNonPersonalized

	if isAdLink then
		if flag then
			flaggedMutedError("WhyThisAdDisclosureError", "Unexpected universeId for AdLink in WhyThisAdModal")
		end
		return localization.sponsoredDisclosureNoUniverse, isEighteenPlusPersonalized
	end

	if not flag then
		flaggedMutedError("WhyThisAdDisclosureError", "Missing universeId in WhyThisAdModal")
		return localization.sponsoredDisclosureError, isEighteenPlusPersonalized
	end

	if not creatorName then
		flaggedMutedError("WhyThisAdDisclosureError", "Missing creatorName in WhyThisAdModal")
		return localization.sponsoredDisclosureError, isEighteenPlusPersonalized
	end

	return localization.sponsoredDisclosure, isEighteenPlusPersonalized
end

local function WhyThisAdModal(props)
	local dispatch = useDispatch()
	local creatorName, v = useCreatorName(props.universeId)

	local localization = useLocalization({
		sponsoredDisclosure = {
			getSponsoredDisclosureTranslationKey(props.sponsoredUserCohort), -- inferred equivalent call
			CreatorName = creatorName,
			PayerName = props.payerName,
		},
		sponsoredDisclosureError = "Feature.GameDetails.Message.SponsoredDisclosure.Error",
		whyThisAd = "Feature.GameDetails.Label.WhyThisAd",
		adPreferences = "Feature.GameDetails.Message.AdPreferences",
		sponsoredDisclosureNoUniverse = if FFlagLuaAppEnableNxMRoduxApportioning
			then {
				getSponsoredDisclosureNoUniverseTranslationKey(props.sponsoredUserCohort), -- inferred equivalent call
				PayerName = props.payerName,
			}
			else nil,
	})

	local onClose = React.useCallback(function()
		dispatch(CloseCentralOverlay())
	end, { dispatch })

	local onActivated = React.useCallback(function()
		dispatch(CloseCentralOverlay())
		local v = {
			name = AppPage.GenericWebPage,
			detail = FStringLuaAppAdPreferencesUrl,
			extraProps = { title = localization.adPreferences },
		}
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v))
		else
			dispatch(NavigateDown(v))
		end
	end, { dispatch, localization.adPreferences })

	if v == RetrievalStatus.NotStarted or v == RetrievalStatus.Fetching then
		return nil
	end

	local v2
	local text

	if FFlagLuaAppEnableNxMRoduxApportioning then
		local isAdLink = props.contentType == OmniRecommendationsContentType.AdLink
		local flag = props.universeId ~= nil and props.universeId ~= ""
		text, v2 = resolveSponsoredDisclosure(
			props.payerName,
			isAdLink,
			flag,
			creatorName,
			props.sponsoredUserCohort,
			localization
		)
	elseif creatorName and props.payerName then
		text = localization.sponsoredDisclosure
		v2 = props.sponsoredUserCohort == SponsoredUserCohort.EighteenPlusPersonalized
			or props.sponsoredUserCohort == SponsoredUserCohort.EighteenPlusNonPersonalized
	else
		flaggedMutedError("WhyThisAdDisclosureError", "Missing creatorName or payerName in WhyThisAdModal")
		text = localization.sponsoredDisclosureError
	end

	return React.createElement(Dialog.Root, {
		onClose = onClose,
		hasBackdrop = true,
	}, {
		DialogTitle = React.createElement(Dialog.Title, { text = localization.whyThisAd }),

		DialogContent = React.createElement(
			Dialog.Content,
			{ LayoutOrder = 1 },
			{
				ContentView = React.createElement(
					View,
					{ tag = "col auto-xy gap-small" },
					{
						DialogText = React.createElement(Dialog.Text, {
							Text = text,
							LayoutOrder = 1,
						}),

						AdPreferences = if v2
							then React.createElement(Button, {
								text = localization.adPreferences,
								variant = ButtonVariant.Text,
								onActivated = onActivated,
								LayoutOrder = 2,
							})
							else nil,
					}
				),
			}
		),
	})
end

return WhyThisAdModal