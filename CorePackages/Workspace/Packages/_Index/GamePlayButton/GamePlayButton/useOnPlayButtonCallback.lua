local GamePlayButton = script:FindFirstAncestor("GamePlayButton")

local ApiPostPreparePurchase = require(GamePlayButton.ApiPostPreparePurchase)
local GamePlayButtonShareLinkAnalytics = require(GamePlayButton.GamePlayButtonShareLinkAnalytics)
local OpenCentralOverlayForPurchaseGame = require(GamePlayButton.OpenCentralOverlayForPurchaseGame)
local OpenCentralOverlayForUnifiedPurchasePrompt = require(GamePlayButton.OpenCentralOverlayForUnifiedPurchasePrompt)
local PlayButtonReferralSource = require(GamePlayButton.PlayButtonReferralSource)
local PlayButtonStates = require(GamePlayButton.PlayButtonStates)
local PlayButtonTypes = require(GamePlayButton.PlayButtonTypes)

local usePlayButtonLaunchAfterSeventeenPlusUpsell = require(GamePlayButton.PlayButtonLaunchChecks.usePlayButtonLaunchAfterSeventeenPlusUpsell)
local usePlayButtonLaunchGame = require(GamePlayButton.PlayButtonLaunchChecks.usePlayButtonLaunchGame)

local usePlayButtonLaunchWithUxTreatment = require(GamePlayButton.PlayButtonLaunchChecks.usePlayButtonLaunchWithUxTreatment)

local useAgeVerificationOverlayCallback = require(GamePlayButton.PlayButtonLaunchChecks.useAgeVerificationOverlayCallback)

local usePrivatePlaytestLaunchWithUpsell = require(GamePlayButton.PlayButtonLaunchChecks.usePrivatePlaytestLaunchWithUpsell)

local parent = GamePlayButton.Parent
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useRouteName = require(parent.Navigation).useRouteName
local RobloxAppHooks = require(parent.RobloxAppHooks)
local useRoactService = RobloxAppHooks.useRoactService
local RoactServiceTags = require(parent.RoactServiceTags)
local RoactAnalytics = RoactServiceTags.RoactAnalytics
local RoactNetworking = RoactServiceTags.RoactNetworking
local AppUpdateService = RoactServiceTags.AppUpdateService
local joinGamePlayButton = require(parent.DiscoveryAnalytics).Points.joinGamePlayButton
local unlockPlayIntent = require(parent.DiscoveryAnalytics).Events.unlockPlayIntent
local invalidPlayIntent = require(parent.DiscoveryAnalytics).Events.invalidPlayIntent
local AppEventIngestService = require(parent.RoactServiceTags).AppEventIngestService
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger
local RobloxAppUpdate = require(parent.RobloxAppUpdate)
local HandleUpdate = RobloxAppUpdate.HandleUpdate
local launchPlaytestWithLoadingState = require(parent.BuildExperiencePlaytestLaunch.launchPlaytestWithLoadingState)
local GameProductInfoRodux = require(parent.GameProductInfoRodux)
local useGameProductInfoSelector = GameProductInfoRodux.useGameProductInfoSelector
local GameHydrationReact = require(parent.GameHydrationReact)
local closeCentralOverlay = require(parent.CentralOverlay).Thunks.CloseCentralOverlay
local FetchGamePlayabilityAndProductInfo = require(parent.GameDetailRodux).FetchGamePlayabilityAndProductInfo
local PurchasePromptLite = require(parent.PurchasePromptLite)
local ProductPurchaseSurface = PurchasePromptLite.Enums.ProductPurchaseSurface
local getIsUserEligibleForUnifiedPurchaseFlow = PurchasePromptLite.getIsUserEligibleForUnifiedPurchaseFlow
local GetFFlagIsSquadEnabled = require(parent.SharedFlags).GetFFlagIsSquadEnabled
local GetFFlagLuaAppEnableVirtualEventPlaceId = require(parent.SharedFlags).GetFFlagLuaAppEnableVirtualEventPlaceId
local FFlagShipUnifiedPurchaseFlowToPaidAccess = require(parent.SharedFlags).FFlagShipUnifiedPurchaseFlowToPaidAccess
local CreateExperienceInvite = require(parent.Squads.Thunks).CreateExperienceInvite

local SquadExternalContractContext = require(parent.SquadsCore.SquadExternalContractProvider).SquadExternalContractContext
local SquadExperienceInviteType = require(parent.SquadsCore.Enums).SquadExperienceInviteType
local SquadExperienceInviteSource = require(parent.SquadsCore.Enums).SquadExperienceInviteSource
local PlayabilityRodux = require(parent.PlayabilityRodux)

local canPerformBinaryUpdateEnabled = game:GetEngineFeature("CanPerformBinaryUpdateEnabled")
local FFlagEnableSquadRegroupExperimentation = require(parent.SharedFlags).FFlagEnableSquadRegroupExperimentation
local FFlagLuaAppPlayableUxTreatment = require(parent.SharedFlags).FFlagLuaAppPlayableUxTreatment
local FFlagEnablePrivatePartyStartJoin = require(parent.SharedFlags).FFlagEnablePrivatePartyStartJoin

local FFlagBuildExperienceSuggestedContentRating = require(parent.SharedFlags).FFlagBuildExperienceSuggestedContentRating

local FFlagLuaAppPlayButtonLoadingDurationTelemetry = require(parent.SharedFlags).FFlagLuaAppPlayButtonLoadingDurationTelemetry
local FFlagLuaAppLaunchWhenLoadingEdp = require(parent.SharedFlags).FFlagLuaAppLaunchWhenLoadingEdp
local FFlagEnableGameJoinEarlyAccess = require(parent.SharedFlags).FFlagEnableGameJoinEarlyAccess
local FFlagLuaAppLaunchWhenLoadingForce = require(parent.SharedFlags).FFlagLuaAppLaunchWhenLoadingForce
local FFlagLuaAppPlayButtonPrivatePT = require(parent.SharedFlags).FFlagLuaAppPlayButtonPrivatePT
local FFlagBuildExperienceUnreadService = require(parent.SharedFlags).FFlagBuildExperienceUnreadService

local CreatorAgentChat =
	if FFlagBuildExperienceUnreadService then require(parent.DataHydration.CreatorAgentChat) else nil

local FFlagLuaAppPrivatePlaytestEarlyTesting = require(parent.SharedFlags).FFlagLuaAppPrivatePlaytestEarlyTesting

local FFlagLuaAppPrivatePlaytestWithoutBuildMode = require(parent.SharedFlags).FFlagLuaAppPrivatePlaytestWithoutBuildMode

local FFlagLuaAppPlayButtonPrivatePTEnableSingleButton = require(parent.SharedFlags).FFlagLuaAppPlayButtonPrivatePTEnableSingleButton

local FFlagLuaAppPlayButtonPrivatePTEnableDualButton = require(parent.SharedFlags).FFlagLuaAppPlayButtonPrivatePTEnableDualButton
local FFlagLuaAppCloudClientPlayButtonOffer = require(parent.SharedFlags).FFlagLuaAppCloudClientPlayButtonOffer

local FFlagLuaAppPlayButtonShowedMaturityRating = require(parent.SharedFlags).FFlagLuaAppPlayButtonShowedMaturityRating

local usePlayButtonLaunchWithCloudClientOffer = if FFlagLuaAppCloudClientPlayButtonOffer
	then require(GamePlayButton.PlayButtonLaunchChecks.usePlayButtonLaunchWithCloudClientOffer)
	else nil

local function acknowledgePlaytestLaunch(universeId) -- 3 equivalent calls inferred from this helper
	CreatorAgentChat.getUnreadStore(false).acknowledge({
		kind = "playtest",
		event = FFlagBuildExperienceSuggestedContentRating and "launchPlaytest" or nil,
		universeId = tostring(universeId),
	})
end

return function(universeId, referralSource, ctx, _, p, p2, kind, flag: boolean?, flag2: boolean?)
	local roactService = useRoactService(RoactAnalytics)
	local roactService2 = useRoactService(AppUpdateService)
	local roactService3 = useRoactService(AppEventIngestService)

	local dispatch = useDispatch()
	local result = useSelector(function(p)
		return p.GameDetails[universeId]
	end)
	local gameInfo = GameHydrationReact.useGameInfo(universeId)
	local gameProductInfoSelector = useGameProductInfoSelector(universeId)
	local result2 = useSelector(function(p)
		return p.PlayabilityStatus[universeId]
	end)
	local experienceIconUrl = GameHydrationReact.useGameIcon(universeId)

	local pageName = useRouteName()

	local squadExternalContract =
		if GetFFlagIsSquadEnabled() then React.useContext(SquadExternalContractContext) else nil

	local rootPlaceId = result and result.rootPlaceId or gameInfo and gameInfo.rootPlaceId or nil

	kind = GetFFlagLuaAppEnableVirtualEventPlaceId() and kind ~= "0" and kind or rootPlaceId

	local name = result and result.name or gameInfo and gameInfo.name or nil
	local text
	if FFlagLuaAppPlayButtonPrivatePT then
		local id = result and result.creator and result.creator.id
			or gameInfo and gameInfo.creator and gameInfo.creator.id
			or nil

		text = if id ~= nil then tostring(id) else nil
	end
	local playButtonLaunchGame = usePlayButtonLaunchGame(
		universeId,
		kind,
		rootPlaceId,
		referralSource,
		ctx,
		p,
		p2,
		if FFlagLuaAppPlayButtonShowedMaturityRating then flag2 else nil
	)
	local playButtonLaunchWithCloudClientOffer
	if FFlagLuaAppCloudClientPlayButtonOffer then
		playButtonLaunchWithCloudClientOffer = usePlayButtonLaunchWithCloudClientOffer(
			universeId,
			kind,
			rootPlaceId,
			result2,
			pageName,
			playButtonLaunchGame
		)
	end

	local playButtonLaunchWithUxTreatment
	if FFlagLuaAppPlayableUxTreatment then
		playButtonLaunchWithUxTreatment = usePlayButtonLaunchWithUxTreatment(
			result2,
			universeId,
			if FFlagLuaAppCloudClientPlayButtonOffer then playButtonLaunchWithCloudClientOffer else playButtonLaunchGame,
			pageName
		)
	end

	local playButtonLaunchAfterSeventeenPlusUpsell = usePlayButtonLaunchAfterSeventeenPlusUpsell(
		result2,
		universeId,
		if FFlagLuaAppPlayableUxTreatment then playButtonLaunchWithUxTreatment elseif FFlagLuaAppCloudClientPlayButtonOffer then playButtonLaunchWithCloudClientOffer else playButtonLaunchGame,
		pageName
	)
	local ageVerificationOverlayCallback = useAgeVerificationOverlayCallback(
		universeId,
		if FFlagLuaAppCloudClientPlayButtonOffer then playButtonLaunchWithCloudClientOffer else playButtonLaunchGame,
		playButtonLaunchAfterSeventeenPlusUpsell
	)

	local callback = React.useCallback(function(p, p3: string?)
		local fn = if game:GetEngineFeature("VoiceChatSupported")
			then function()
				ageVerificationOverlayCallback(p, p3)
			end
			else function()
				playButtonLaunchAfterSeventeenPlusUpsell(p, p3)
			end

		HandleUpdate(dispatch, roactService2, canPerformBinaryUpdateEnabled, roactService, ctx, fn)
	end, {
		roactService,
		roactService2,
		canPerformBinaryUpdateEnabled,
		ctx,
		ageVerificationOverlayCallback,
		playButtonLaunchAfterSeventeenPlusUpsell,
		dispatch,
	})

	local roactService4 = useRoactService(RoactNetworking)

	local v = FFlagLuaAppLaunchWhenLoadingForce or FFlagLuaAppLaunchWhenLoadingEdp and flag == true

	local privatePlaytestLaunchWithUpsell
	if FFlagLuaAppPlayButtonPrivatePT then
		local callback2 = React.useCallback(
			function(callback, p3: string?)
				local v = if kind ~= nil then tonumber(kind) else nil
				if v == nil then
					DiscoveryEventErrorLogger.reportError(
						"PlaytestLaunchMissingPlaceId",
						`Cannot launch private Playtest without a valid placeId for universeId {universeId}`
					)
					return
				end

				local v2 = if FFlagLuaAppPlayButtonShowedMaturityRating then flag2 == true else nil

				local v3
				if FFlagLuaAppPrivatePlaytestEarlyTesting or FFlagLuaAppPrivatePlaytestWithoutBuildMode then
					v3 = launchPlaytestWithLoadingState(
						v,
						p,
						nil,
						nil,
						true,
						v2
					)
				else
					v3 = launchPlaytestWithLoadingState(
						v,
						p,
						true,
						nil,
						nil,
						v2
					)
				end
				if v3 and callback ~= nil then
					callback(p3)
				end
			end,
			{
				kind,
				p,
				universeId,
				if FFlagLuaAppPlayButtonShowedMaturityRating then flag2 else nil,
			}
		)

		local callback3
		if FFlagLuaAppPlayButtonPrivatePTEnableSingleButton then
			callback3 = callback
		else
			callback3 = callback2
		end

		privatePlaytestLaunchWithUpsell = usePrivatePlaytestLaunchWithUpsell(
			result2,
			tostring(universeId),
			callback3,
			ctx,
			pageName,
			text
		)
	end

	local callback2 = React.useCallback(
		function(playButtonState, p, p3)
			joinGamePlayButton(roactService.InfluxDb, "playButtonClicked", {
				isUniversalApp = true,
				referralSource = referralSource,
				placeId = rootPlaceId,
				buttonState = playButtonState and playButtonState or "Invalid",
				ctx = ctx,
			})
			if referralSource == PlayButtonReferralSource.ExperienceDetailsLink then
				GamePlayButtonShareLinkAnalytics(roactService, {
					placeId = if GetFFlagLuaAppEnableVirtualEventPlaceId() then kind else rootPlaceId,
					playButtonState = playButtonState,
					universeId = universeId,
				})
			end

			if playButtonState == PlayButtonStates.Playable or playButtonState == PlayButtonStates.ActionNeeded then
				if FFlagLuaAppPlayButtonPrivatePTEnableSingleButton then
					local privatePlaytestInfo = result2 and result2.privatePlaytestInfo or nil
					if playButtonState == PlayButtonStates.ActionNeeded and privatePlaytestInfo ~= nil then
						if FFlagBuildExperienceUnreadService then
							acknowledgePlaytestLaunch(universeId) -- inferred equivalent call
						end
						privatePlaytestLaunchWithUpsell(
							p,
							"PlaytestPlayButtonClick"
						)
						return
					end
					if FFlagBuildExperienceUnreadService and privatePlaytestInfo ~= nil then
						acknowledgePlaytestLaunch(universeId) -- inferred equivalent call
					end
				end

				callback(p)
			elseif playButtonState == PlayButtonStates.PaidAccess then
				local price = gameProductInfoSelector and gameProductInfoSelector.price or nil
				local productId = gameProductInfoSelector and gameProductInfoSelector.productId or nil
				local sellerId = gameProductInfoSelector and gameProductInfoSelector.sellerId or nil
				local universeId2 = gameProductInfoSelector and gameProductInfoSelector.universeId or nil
				local function onFlowComplete()
					dispatch(closeCentralOverlay())
				end
				local function onPurchaseSuccess()
					dispatch(FetchGamePlayabilityAndProductInfo.Fetch(roactService4, universeId2))
				end
				local function initiateLegacyPurchaseFlow() -- 2 equivalent calls inferred from this helper
					dispatch(
						OpenCentralOverlayForPurchaseGame(
							universeId2,
							name,
							price,
							productId,
							sellerId,
							{ pageName }
						)
					)
				end

				if FFlagShipUnifiedPurchaseFlowToPaidAccess then
					dispatch(OpenCentralOverlayForUnifiedPurchasePrompt({
						productPayload = {
							universeId = universeId2,
							kind = "Experience",
							experienceName = name,
							experienceIconUrl = experienceIconUrl,
						},
						purchaseCallbacks = {
							onFlowComplete = onFlowComplete,
							onPurchaseSuccess = onPurchaseSuccess,
						},
						purchaseAnalyticsMetadata = { surface = ProductPurchaseSurface.PaidAccess },
					}))
				else
					getIsUserEligibleForUnifiedPurchaseFlow(roactService4)
						:andThen(function(flag)
							if flag then
								dispatch(OpenCentralOverlayForUnifiedPurchasePrompt({
									productPayload = {
										universeId = universeId2,
										kind = "Experience",
										experienceName = name,
										experienceIconUrl = experienceIconUrl,
									},
									purchaseCallbacks = {
										onFlowComplete = onFlowComplete,
										onPurchaseSuccess = onPurchaseSuccess,
									},
									purchaseAnalyticsMetadata = {
										surface = ProductPurchaseSurface.PaidAccess,
									},
								}))
							else
								initiateLegacyPurchaseFlow() -- inferred equivalent call
							end
						end)
						:catch(function(_)
							initiateLegacyPurchaseFlow() -- inferred equivalent call
						end)
				end
			elseif playButtonState == PlayButtonStates.DemoMode then
				callback(p, "DemoPlayButtonClick")
			elseif FFlagLuaAppPlayButtonPrivatePTEnableDualButton and playButtonState == PlayButtonStates.Playtest then
				if FFlagBuildExperienceUnreadService then
					acknowledgePlaytestLaunch(universeId) -- inferred equivalent call
				end
				privatePlaytestLaunchWithUpsell(p, "PlaytestPlayButtonClick")
			elseif playButtonState == PlayButtonStates.FiatPaidAccess then
				if rootPlaceId and gameProductInfoSelector and gameProductInfoSelector.fiatBasePriceId then
					dispatch(
						ApiPostPreparePurchase.Fetch(
							roactService4,
							rootPlaceId,
							universeId,
							gameProductInfoSelector.fiatBasePriceId
						)
					)

					unlockPlayIntent(roactService3, {
						universeId = universeId,
						upsellName = "FiatPurchase",
						playabilityStatus = result2 and result2.playabilityStatus or nil,
						pageName = pageName,
					})
				end
			elseif playButtonState == PlayButtonStates.Loading then
				invalidPlayIntent(ctx, {
					universeId = universeId,
					playButtonState = playButtonState,
					playabilityStatus = result2 and result2.playabilityStatus or nil,
					pageName = if FFlagLuaAppPlayButtonLoadingDurationTelemetry then pageName else nil,
				})

				if v then
					callback(p)
				end
			elseif GetFFlagIsSquadEnabled() and playButtonState == PlayButtonStates.PlayableWithParty then
				if rootPlaceId then
					dispatch(
						CreateExperienceInvite(
							rootPlaceId,
							squadExternalContract,
							if FFlagEnableSquadRegroupExperimentation then SquadExperienceInviteSource.Default else nil,
							if FFlagEnablePrivatePartyStartJoin and p3 and p3.isPrivateParty then SquadExperienceInviteType.PlayWithPartyInPrivatePartyServer else nil
						)
					)
				end
			else
				if playButtonState == PlayButtonStates.WaitingForParty then
					invalidPlayIntent(ctx, {
						universeId = universeId,
						playButtonState = playButtonState,
						playabilityStatus = result2 and result2.playabilityStatus or nil,
						pageName = if FFlagLuaAppPlayButtonLoadingDurationTelemetry then pageName else nil,
					})
					return
				end
				if
					playButtonState == PlayButtonStates.UnplayableOther
					or FFlagEnableGameJoinEarlyAccess and playButtonState == PlayButtonStates.EarlyAccessLocked
				then
					invalidPlayIntent(ctx, {
						universeId = universeId,
						playButtonState = playButtonState,
						playabilityStatus = result2 and result2.playabilityStatus or nil,
						pageName = if FFlagLuaAppPlayButtonLoadingDurationTelemetry then pageName else nil,
					})
					return
				end
				error(`invalid play button state {playButtonState}!`)
			end
		end,
		{
			roactService,
			roactService2,
			canPerformBinaryUpdateEnabled,
			universeId,
			if GetFFlagLuaAppEnableVirtualEventPlaceId() or FFlagLuaAppPlayButtonPrivatePT then kind else nil,
			rootPlaceId,
			name,
			referralSource,
			ctx,
			callback,
			gameProductInfoSelector,
			pageName,
			if FFlagLuaAppPlayButtonPrivatePT then p else nil,
			if FFlagLuaAppPlayButtonPrivatePT then privatePlaytestLaunchWithUpsell else nil,
			if GetFFlagIsSquadEnabled() then squadExternalContract else nil,
			result2,
			dispatch,
			roactService3,
			experienceIconUrl,
			roactService4,
			if FFlagLuaAppLaunchWhenLoadingForce or FFlagLuaAppLaunchWhenLoadingEdp then v else nil,
		}
	)

	return callback2
end