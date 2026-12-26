local GamePlayButton = script:FindFirstAncestor("GamePlayButton")
local PlayButtonStates = require(GamePlayButton.PlayButtonStates)
local FetchGamePlayButtonData = require(GamePlayButton.FetchGamePlayButtonData)
local ApiPostPreparePurchase = require(GamePlayButton.ApiPostPreparePurchase)
local PlaytestUnlockUpsell = require(GamePlayButton.PlaytestUnlockUpsell)

local parent = GamePlayButton.Parent
local FFlagEnableGameJoinEarlyAccess = require(parent.SharedFlags).FFlagEnableGameJoinEarlyAccess
local GetFFlagIsSquadEnabled = require(parent.SharedFlags).GetFFlagIsSquadEnabled

local React = require(parent.React)
local PlayabilityRodux = require(parent.PlayabilityRodux)
local DiscoveryTypes = require(parent.DiscoveryTypes)
local PlayabilityStatusEnum = DiscoveryTypes.PlayabilityStatusEnum
local retrievalStatus = require(parent.Http).Enum.RetrievalStatus
local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local FetchGamePlayabilityAndProductInfo = require(parent.GameDetailRodux).FetchGamePlayabilityAndProductInfo
local GameProductInfoRodux = require(parent.GameProductInfoRodux)
local GamesProductInfoReducer = GameProductInfoRodux.GamesProductInfoReducer
local RoduxSquads = require(parent.RoduxSquads)
local useCurrentSquadSelector = RoduxSquads.Hooks.useCurrentSquadSelector
local useIsExperienceInvitePending = require(parent.Squads.useIsExperienceInvitePending)
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local useRouteName = require(parent.Navigation).useRouteName
local sendPlayButtonLoadingDuration = require(parent.DiscoveryAnalytics).Events.sendPlayButtonLoadingDuration

local FFlagLuaAppParentUpsellPolicy = require(parent.SharedFlags).FFlagLuaAppParentUpsellPolicy

local FFlagLuaAppEnablePlayableStateWhenLoading = require(parent.SharedFlags).FFlagLuaAppEnablePlayableStateWhenLoading

local FFlagLuaAppSupportDisablePlayableWhenLoading = require(parent.SharedFlags).FFlagLuaAppSupportDisablePlayableWhenLoading

local FFlagLuaAppDisablePlayableWhenLoadingForce = require(parent.SharedFlags).FFlagLuaAppDisablePlayableWhenLoadingForce
local FFlagLuaAppPlayButtonAmpAgeCheckFlow = require(parent.SharedFlags).FFlagLuaAppPlayButtonAmpAgeCheckFlow
local FFlagLuaAppParentApprovedExperiences = require(parent.SharedFlags).FFlagLuaAppParentApprovedExperiences

local FFlagLuaAppPlayButtonLoadingDurationTelemetry = require(parent.SharedFlags).FFlagLuaAppPlayButtonLoadingDurationTelemetry

local FFlagLuaAppPlayButtonPrivatePTEnableSingleButton = require(parent.SharedFlags).FFlagLuaAppPlayButtonPrivatePTEnableSingleButton

local FFlagLuaAppPlayButtonPrivatePTEnableDualButton = require(parent.SharedFlags).FFlagLuaAppPlayButtonPrivatePTEnableDualButton
local defineFastFlag = game:DefineFastFlag("LuaAppPlaytestSingleBlocksPlayable", false)

local FFlagLuaAppEnableFlexibleFeatureTileVariants = require(parent.SharedFlags).FFlagLuaAppEnableFlexibleFeatureTileVariants

local function selectPlayButtonState(
	fetchingStatus,
	data,
	p,
	p2,
	flag: boolean?,
	p3,
	appPolicy: boolean?,
	flag2: boolean?
)
	local v

	if fetchingStatus == retrievalStatus.Done and data ~= nil then
		local hasType
		if FFlagLuaAppPlayButtonPrivatePTEnableSingleButton then
			hasType = data.privatePlaytestInfo ~= nil
				and not data.privatePlaytestInfo.isPlayable
				and PlaytestUnlockUpsell.getType(data.privatePlaytestInfo.playabilityStatus) ~= nil
		end

		if data.isPlayable == true and (not defineFastFlag or not hasType) then
			v = PlayButtonStates.Playable
		elseif FFlagLuaAppPlayButtonPrivatePTEnableSingleButton and hasType then
			v = PlayButtonStates.ActionNeeded
		elseif
			data.playabilityStatus == PlayabilityStatusEnum.PurchaseRequired
			and p ~= nil
			and p.isForSale == true
		then
			v = PlayButtonStates.PaidAccess
		elseif
			data.playabilityStatus == PlayabilityStatusEnum.FiatPurchaseRequired
			and p ~= nil
			and p.isForSale == true
		then
			v = PlayButtonStates.FiatPaidAccess
		elseif
			FFlagLuaAppPlayButtonAmpAgeCheckFlow
			and (
				data.playabilityStatus == PlayabilityStatusEnum.ContextualPlayabilityUnverifiedSeventeenPlusUser
				or (not FFlagLuaAppParentUpsellPolicy or appPolicy)
					and (
						data.playabilityStatus == PlayabilityStatusEnum.ContextualPlayabilityAgeRecommendationParentalControls
						or FFlagLuaAppParentApprovedExperiences
							and data.playabilityStatus == PlayabilityStatusEnum.ContextualPlayabilityRequireParentApproval
					)
				or data.playabilityStatus == PlayabilityStatusEnum.ContextualPlayabilityAgeCheckRequired
			)
		then
			v = PlayButtonStates.ActionNeeded
		elseif
			not FFlagLuaAppPlayButtonAmpAgeCheckFlow
			and data.playabilityStatus == PlayabilityStatusEnum.ContextualPlayabilityUnverifiedSeventeenPlusUser
			or not FFlagLuaAppPlayButtonAmpAgeCheckFlow
				and (not FFlagLuaAppParentUpsellPolicy or appPolicy)
				and (
					data.playabilityStatus == PlayabilityStatusEnum.ContextualPlayabilityAgeRecommendationParentalControls
					or FFlagLuaAppParentApprovedExperiences
						and data.playabilityStatus == PlayabilityStatusEnum.ContextualPlayabilityRequireParentApproval
				)
		then
			v = PlayButtonStates.ActionNeeded
		elseif
			FFlagEnableGameJoinEarlyAccess
			and flag2
			and data.playabilityStatus == PlayabilityStatusEnum.PlusSubscriptionRequired
		then
			v = PlayButtonStates.EarlyAccessLocked
		else
			v = PlayButtonStates.UnplayableOther
		end
	else
		v = PlayButtonStates.Playable
	end

	if
		GetFFlagIsSquadEnabled()
		and v == PlayButtonStates.Playable
		and p2
		and #p2.members > 1
		and (not p3 or not p3.maxPlayers or p3.maxPlayers > 1)
	then
		if flag then
			return PlayButtonStates.WaitingForParty
		end
		v = PlayButtonStates.PlayableWithParty
	end

	return v
end

local function selectSecondaryPlayButtonState(p: string, data)
	if data == nil then
		return nil
	end

	if FFlagLuaAppPlayButtonPrivatePTEnableDualButton and data.privatePlaytestInfo ~= nil then
		local privatePlaytestInfo = data.privatePlaytestInfo
		local kind = PlaytestUnlockUpsell.getType(privatePlaytestInfo.playabilityStatus)

		if p == PlayButtonStates.ActionNeeded then
			return nil
		end

		if privatePlaytestInfo.isPlayable or kind ~= nil then
			return PlayButtonStates.Playtest
		end
	end

	local isPaidAccess = p == PlayButtonStates.PaidAccess
		or p == PlayButtonStates.FiatPaidAccess
		or data.playabilityStatus == PlayabilityStatusEnum.FiatPurchaseDeviceRestricted
			and p == PlayButtonStates.UnplayableOther
		or data.playabilityStatus == PlayabilityStatusEnum.ContextualPlayabilityRegionalAvailability
			and p == PlayButtonStates.UnplayableOther

	if isPaidAccess and data.demoModeAvailable then
		return PlayButtonStates.DemoMode
	end

	return nil
end

return function(p, current, duration: number?, flag: boolean?, flag2: boolean?, current2: string?, flag3: boolean?)
	local dispatch = useDispatch()

	React.useEffect(function()
		if FFlagLuaAppEnableFlexibleFeatureTileVariants and current == "" then
			return
		end

		local thread
		if duration ~= nil and duration > 0 then
			thread = task.delay(duration, function()
				thread = nil
				dispatch(FetchGamePlayButtonData.Fetch(p, current))
			end)
		else
			dispatch(FetchGamePlayButtonData.Fetch(p, current))
		end

		return function()
			if thread ~= nil then
				task.cancel(thread)
			end
		end
	end, { current, duration })

	local appPolicy
	if FFlagLuaAppParentUpsellPolicy then
		appPolicy = useAppPolicy(function(p)
			return p.getShouldShowVpcPlayButtonUpsells()
		end)
	end

	local v
	if FFlagLuaAppSupportDisablePlayableWhenLoading then
		local appPolicy2 = useAppPolicy(function(p)
			return p.getDisablePlayableWhenLoading()
		end)

		v = FFlagLuaAppDisablePlayableWhenLoadingForce or appPolicy2
	end

	local currentSquadSelector = if GetFFlagIsSquadEnabled() then useCurrentSquadSelector() else nil
	local isExperienceInvitePending = if GetFFlagIsSquadEnabled() then useIsExperienceInvitePending() else nil
	local data = useSelector(function(p)
		return p.PlayabilityStatus and p.PlayabilityStatus[current] or nil
	end)
	local earlyAccess
	if FFlagEnableGameJoinEarlyAccess then
		local useGameJoinEarlyAccess = require(GamePlayButton.EarlyAccess.useGameJoinEarlyAccess)
		earlyAccess = useGameJoinEarlyAccess(current, data)

		local isPendingUnlock = earlyAccess ~= nil and earlyAccess.isPendingUnlock == true
		local unlockRefetchTick = if earlyAccess ~= nil then earlyAccess.unlockRefetchTick else 0
		local gainedSubscription = earlyAccess ~= nil and earlyAccess.gainedSubscription == true
		React.useEffect(function()
			if isPendingUnlock or gainedSubscription then
				dispatch(FetchGamePlayButtonData.Fetch(p, current, true))
			end
		end, { isPendingUnlock, unlockRefetchTick, gainedSubscription, current })
	end

	local result = useSelector(function(p)
		if FetchGamePlayButtonData.IsLoading(p, current) then
			if FFlagLuaAppEnablePlayableStateWhenLoading then
				if flag and (not FFlagLuaAppSupportDisablePlayableWhenLoading or not v) then
					if GetFFlagIsSquadEnabled() and currentSquadSelector and #currentSquadSelector.members > 1 then
						if isExperienceInvitePending then
							return PlayButtonStates.WaitingForParty
						end
						return PlayButtonStates.PlayableWithParty
					end

					return PlayButtonStates.Playable
				end

				return PlayButtonStates.Loading
			end

			return PlayButtonStates.Loading
		end

		if ApiPostPreparePurchase.GetFetchingStatus(p, current) == retrievalStatus.Fetching then
			return PlayButtonStates.Loading
		end

		local fetchingStatus = FetchGamePlayabilityAndProductInfo.GetFetchingStatus(p, current)
		local v2 = p[GamesProductInfoReducer.key] and p[GamesProductInfoReducer.key][current] or nil

		if GetFFlagIsSquadEnabled() then
			local gameDetail = p.GameDetails[current]

			return selectPlayButtonState(
				fetchingStatus,
				data,
				v2,
				currentSquadSelector,
				isExperienceInvitePending,
				gameDetail,
				if FFlagLuaAppParentUpsellPolicy then appPolicy else nil,
				if FFlagEnableGameJoinEarlyAccess then flag3 else nil
			)
		end
		return selectPlayButtonState(
			fetchingStatus,
			data,
			v2,
			nil,
			nil,
			nil,
			if FFlagLuaAppParentUpsellPolicy then appPolicy else nil,
			if FFlagEnableGameJoinEarlyAccess then flag3 else nil
		)
	end)

	if FFlagLuaAppPlayButtonLoadingDurationTelemetry then
		local current3 = useRouteName()

		local ref = React.useRef(nil)
		local ref2 = React.useRef(nil)
		local ref3 = React.useRef(nil)
		local ref4 = React.useRef(nil)

		local ref5 = React.useRef(result)
		ref5.current = result

		local ref6 = React.useRef(data)
		ref6.current = data

		local callback = React.useCallback(function(endReason: string)
			local current = ref.current
			local refCurrent = ref2.current
			local current4 = ref3.current
			if not current or not refCurrent then
				return
			end

			ref.current = nil
			ref2.current = nil

			sendPlayButtonLoadingDuration({
				universeId = refCurrent,
				durationMs = math.floor((os.clock() - current) * 1000),
				endReason = endReason,
				endPlayButtonState = ref5.current,
				endPlayabilityStatus = ref6.current and ref6.current.playabilityStatus or nil,

				pageName = ref4.current,
			}, current4)

			ref3.current = nil
			ref4.current = nil
		end, {})

		React.useEffect(
			function()
				if result == PlayButtonStates.Loading then
					if not flag2 then
						return
					end

					if not ref.current then
						ref.current = os.clock()
						ref2.current = current
						ref3.current = current2
						ref4.current = current3
					elseif ref2.current ~= current then
						callback("universeChanged")
						ref.current = os.clock()
						ref2.current = current
						ref3.current = current2
						ref4.current = current3
					end
				else
					callback("stateChanged")
				end
			end,
			{
				result,
				callback,
				current,
				flag2,
				current2,
				current3,
			}
		)

		React.useEffect(function()
			return function()
				callback("unmounted")
			end
		end, { callback })
	end

	return {
		playButtonState = result,
		secondaryPlayButtonState = selectSecondaryPlayButtonState(result, data),
		playabilityStatus = data,
		earlyAccess = earlyAccess,
	}
end