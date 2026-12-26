local GamePlayButton = script:FindFirstAncestor("GamePlayButton")
local PlayButtonTypes = require(GamePlayButton.PlayButtonTypes)

local parent = GamePlayButton.Parent
local React = require(parent.React)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local useRoactService = RobloxAppHooks.useRoactService
local RoactServiceTags = require(parent.RoactServiceTags)
local RoactAnalytics = RoactServiceTags.RoactAnalytics
local AppEventIngestService = RoactServiceTags.AppEventIngestService
local AppGame = RoactServiceTags.AppGame
local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local gamePlayIntent = DiscoveryAnalytics.Events.gamePlayIntent
local joinGamePlayButton = DiscoveryAnalytics.Points.joinGamePlayButton
local GameVotesRodux = require(parent.GameVotesRodux)
local ReasonForNotVoteable = GameVotesRodux.Enums.ReasonForNotVoteable
local ClearUserGameVotes = GameVotesRodux.UserGameVotes.ClearUserGameVotes
local IsVRAppBuild = require(parent.AppCommonLib).IsVRAppBuild
local SplashScreenManager = require(parent.SplashScreenManager).SplashScreenManager
local LaunchGame = require(parent.GameLaunch).LaunchGame
local FFlagDeferInExperienceRbxmDownload = require(parent.SharedFlags).FFlagDeferInExperienceRbxmDownload
local Dash = require(parent.Dash)

local GetFFlagLuaAppEnableVirtualEventPlaceId = require(parent.SharedFlags).GetFFlagLuaAppEnableVirtualEventPlaceId

local FFlagLuaAppEnableStratusStreamingTestOnly = require(parent.SharedFlags).FFlagLuaAppEnableStratusStreamingTestOnly
local FFlagLuaAppStratusPassUniverseId = require(parent.SharedFlags).FFlagLuaAppStratusPassUniverseId

local navigateToRoute = require(parent.NavigationRodux).Thunks.NavigateToRoute
local AppPage = require(parent.RobloxAppEnums).AppPage
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local FFlagLuaAppEnablePlayButtonThrottle = require(parent.SharedFlags).FFlagLuaAppEnablePlayButtonThrottle
local FIntLuaAppPlayButtonThrottleTimeSeconds = require(parent.SharedFlags).FIntLuaAppPlayButtonThrottleTimeSeconds
local FFlagLuaAppFixLaunchGameSourceParam = require(parent.SharedFlags).FFlagLuaAppFixLaunchGameSourceParam
local FFlagLuaAppCloudClientPlayButtonOffer = require(parent.SharedFlags).FFlagLuaAppCloudClientPlayButtonOffer

local FFlagLuaAppPlayButtonShowedMaturityRating = require(parent.SharedFlags).FFlagLuaAppPlayButtonShowedMaturityRating

return function(universeId, p, rootPlaceId, referralSource, ctx, launchSource, extraParams, flag: boolean?)
	local roactService = useRoactService(RoactAnalytics)
	local roactService2 = useRoactService(AppEventIngestService)
	local roactService3 = useRoactService(AppGame)

	local result = useSelector(function(p)
		return p.UserGameVotes[universeId]
	end)
	local dispatch = useDispatch()

	local ref = if FFlagLuaAppEnablePlayButtonThrottle then React.useRef(0) else nil

	local callback = React.useCallback(
		function(callback, actionType: string?, p2)
			if FFlagLuaAppEnablePlayButtonThrottle then
				local now = tick()
				if now - ref.current < FIntLuaAppPlayButtonThrottleTimeSeconds then
					return
				end
				ref.current = now
			end

			if
				not (
					(not GetFFlagLuaAppEnableVirtualEventPlaceId() or p and rootPlaceId)
					and (GetFFlagLuaAppEnableVirtualEventPlaceId() or rootPlaceId)
				)
			then
				return
			end

			if callback ~= nil then
				callback(actionType)
			else
				gamePlayIntent(roactService2, "PlayButton", {
					placeId = if GetFFlagLuaAppEnableVirtualEventPlaceId() then p else rootPlaceId,
					rootPlaceId = tonumber(rootPlaceId),
					referralSource = referralSource,
					universeId = universeId,
					launchData = if extraParams and extraParams.launchData then extraParams.launchData else nil,
					tileType = if extraParams then extraParams.tileType else nil,
					nativeAdData = if extraParams then extraParams.nativeAdData else nil,
					actionType = actionType,
				})
			end

			joinGamePlayButton(roactService.InfluxDb, "gamePlayIntent", {
				isUniversalApp = true,
				referralSource = referralSource,
				placeId = if GetFFlagLuaAppEnableVirtualEventPlaceId() then p else rootPlaceId,
				ctx = ctx,
				actionType = actionType,
			})

			local cloudClientReservation
			if FFlagLuaAppCloudClientPlayButtonOffer and p2 then
				cloudClientReservation = p2.cloudClientReservation
			end

			if cloudClientReservation ~= nil then
				local list = {
					{
						name = AppPage.VideoServer,
						placeId = if GetFFlagLuaAppEnableVirtualEventPlaceId() then p else rootPlaceId,
						universeId = if FFlagLuaAppStratusPassUniverseId then universeId else nil,
						launchSource = launchSource,
						extraParams = extraParams,
						reservationToken = cloudClientReservation.reservationToken,
						offerKind = cloudClientReservation.offerKind,
						showedMaturityRating = if FFlagLuaAppPlayButtonShowedMaturityRating then flag == true else nil,
					},
				}

				if FFlagSignalsNavP3Dispatch then
					navigationCommands.to(navigationCommands.fromLegacyPage(list[#list]))
				else
					dispatch(navigateToRoute(list))
				end
				return
			end

			if FFlagLuaAppEnableStratusStreamingTestOnly then
				local list = {
					{
						name = AppPage.VideoServer,
						placeId = if GetFFlagLuaAppEnableVirtualEventPlaceId() then p else rootPlaceId,
						universeId = if FFlagLuaAppStratusPassUniverseId then universeId else nil,
						launchSource = launchSource,
						extraParams = extraParams,
						showedMaturityRating = if FFlagLuaAppPlayButtonShowedMaturityRating then flag == true else nil,
					},
				}

				if FFlagSignalsNavP3Dispatch then
					navigationCommands.to(navigationCommands.fromLegacyPage(list[#list]))
				else
					dispatch(navigateToRoute(list))
				end
				return
			end

			if IsVRAppBuild() then
				SplashScreenManager.initialize(36)
				wait(0.3)
			end

			if FFlagDeferInExperienceRbxmDownload then
				extraParams = Dash.join(extraParams or {}, { universeId = universeId })
			end

			if FFlagLuaAppFixLaunchGameSourceParam then
				LaunchGame(
					if GetFFlagLuaAppEnableVirtualEventPlaceId() then p else rootPlaceId,
					referralSource,
					extraParams,
					roactService3,
					launchSource,
					nil,
					if FFlagLuaAppPlayButtonShowedMaturityRating then flag == true else nil
				)
			else
				LaunchGame(
					if GetFFlagLuaAppEnableVirtualEventPlaceId() then p else rootPlaceId,
					launchSource,
					extraParams,
					roactService3,
					nil,
					nil,
					if FFlagLuaAppPlayButtonShowedMaturityRating then flag == true else nil
				)
			end
			if result and result.reasonForNotVoteable == ReasonForNotVoteable.PlayGame then
				dispatch(ClearUserGameVotes(universeId))
			end
		end,
		{
			roactService2,
			roactService,
			roactService3,
			result,
			universeId,
			if GetFFlagLuaAppEnableVirtualEventPlaceId() then p else nil,
			rootPlaceId,
			referralSource,
			ctx,
			extraParams,
			dispatch,
			launchSource,
			if FFlagLuaAppPlayButtonShowedMaturityRating then flag else nil,
		}
	)
	return callback
end