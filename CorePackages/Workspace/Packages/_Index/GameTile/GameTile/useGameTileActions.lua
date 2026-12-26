local GameTile = script:FindFirstAncestor("GameTile")
local parent = GameTile.Parent

local CentralOverlay = require(parent.CentralOverlay)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local Loggers = require(parent.Loggers)
local React = require(parent.React)
local RoactServiceTags = require(parent.RoactServiceTags)
local RoactUtils = require(parent.RoactUtils)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local SharedFlags = require(parent.SharedFlags)

local AbuseVector = require(parent.GenericAbuseReporting.AbuseVector)
local OpenDynamicAbuseReport = require(parent.GenericAbuseReporting.OpenDynamicAbuseReport)

local activateGameNotInterested = require(GameTile.activateGameNotInterested)
local TileOverflowMenuItems = require(GameTile.GameTileConstants).TileOverflowMenuItems

local CloseCentralOverlay = CentralOverlay.Thunks.CloseCentralOverlay
local SetCentralOverlay = CentralOverlay.Actions.SetCentralOverlay
local IconName = Foundation.Enums.IconName
local useLocalization = Localization.Hooks.useLocalization
local flaggedMutedError = Loggers.flaggedMutedError
local RoactNetworking = RoactServiceTags.RoactNetworking
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local CentralOverlayType = RobloxAppEnums.CentralOverlayType
local useRoactService = RobloxAppHooks.useRoactService

local FFlagLuaAppEnableReportExperience = SharedFlags.FFlagLuaAppEnableReportExperience
local FFlagAddThumbnailSelectorReport = SharedFlags.FFlagAddThumbnailSelectorReport
local FFlagLuaAppEnableNxMRoduxApportioning = SharedFlags.FFlagLuaAppEnableNxMRoduxApportioning
local FFlagLuaAppContinueSortInstantPlay = SharedFlags.FFlagLuaAppContinueSortInstantPlay
local FFlagLuaAppNotInterestedMobileSnackbar = SharedFlags.FFlagLuaAppNotInterestedMobileSnackbar

local function useGameTileActions(data, callback)
	local dispatch = useDispatch()
	local networking = useRoactService(RoactNetworking)
	local localizedStrings = useLocalization({
		notInterested = "Feature.GameDetails.Action.NotInterested",
		whyThisAd = "Feature.GameDetails.Action.WhyThisAd",
		reportAd = "Feature.GameDetails.Action.ReportAd",
		reportExperience = FFlagLuaAppEnableReportExperience and "Feature.GameDetails.Action.Report" or nil,
		gameDetails = FFlagLuaAppContinueSortInstantPlay and "Feature.GameDetails.Action.GameDetails" or nil,
		dialogTitle = "Feature.GameDetails.Label.ProvideFeedbackTitle",
		dialogText = "Feature.GameDetails.Message.HelpImproveExperience",
		checkboxListTitle = "Feature.GameDetails.Message.HidingExperienceQuestion",
		tooRepetitive = "Feature.GameDetails.Label.TooRepetitive",
		dontLikeGame = "Feature.GameDetails.Label.DontLikeGame",
		dontLikeImage = "Feature.GameDetails.Label.DontLikeImage",
		inappropriateContent = "Feature.GameDetails.Label.InappropriateContent",
		somethingElse = "Feature.GameDetails.Label.SomethingElse",
		suggestLessOften = FFlagLuaAppNotInterestedMobileSnackbar and "Feature.GameDetails.Message.SuggestLessOften"
			or nil,
	})

	local collectionId = data.collectionId or ""

	local onActivated = if FFlagLuaAppContinueSortInstantPlay
		then React.useCallback(function()
			if data.onGameDetailsActivated then
				data.onGameDetailsActivated()
			end

			if callback then
				callback(TileOverflowMenuItems.GameDetails)
			end
		end, { data.onGameDetailsActivated, callback })
		else nil

	local onActivated2 = React.useCallback(
		function()
			local result = activateGameNotInterested({
				appPage = data.appPage,
				collectionId = collectionId,
				dispatch = dispatch,
				isSponsored = data.isSponsored,
				localizedStrings = localizedStrings,
				networking = networking,
				placeId = data.placeId,
				setGameHidden = data.setGameHidden,
				universeId = data.universeId,
			})

			if result and callback then
				callback(TileOverflowMenuItems.NotInterested)
			end
		end,
		{
			collectionId,
			dispatch,
			localizedStrings,
			networking,
			callback,
			data.appPage,
			data.isSponsored,
			data.placeId,
			data.setGameHidden,
			data.universeId,
		}
	)

	local onActivated3 = React.useCallback(
		function()
			dispatch(SetCentralOverlay(CentralOverlayType.WhyThisAdModal, {
				universeId = data.universeId,
				payerName = data.payerName,
				sponsoredUserCohort = data.sponsoredUserCohort,
				contentType = if FFlagLuaAppEnableNxMRoduxApportioning then data.contentType else nil,
			}))

			if callback then
				callback(TileOverflowMenuItems.WhyThisAd)
			end
		end,
		{
			dispatch,
			data.universeId,
			data.payerName,
			data.sponsoredUserCohort,
			if FFlagLuaAppEnableNxMRoduxApportioning then data.contentType else nil,
			callback,
		}
	)

	local onActivated4 = React.useCallback(
		function()
			if not data.adId then
				flaggedMutedError("ReportSponsoredAdError", "Report ad clicked without valid target ad id")
				return
			end

			dispatch(OpenDynamicAbuseReport({
				abuseVector = AbuseVector.AdV2,
				targetId = data.adId,
				onClose = function()
					dispatch(CloseCentralOverlay())
				end,
			}))

			if callback then
				callback(TileOverflowMenuItems.ReportAd)
			end
		end,
		{
			dispatch,
			data.adId,
			callback,
		}
	)

	local onActivated5 = if FFlagLuaAppEnableReportExperience
		then React.useCallback(
			function()
				if not data.placeId then
					flaggedMutedError(
						"ReportExperienceError",
						"Report experience clicked without valid target place id"
					)
					return
				end

				dispatch(OpenDynamicAbuseReport({
					abuseVector = AbuseVector.GameTile,
					targetId = data.placeId,
					custom = if FFlagAddThumbnailSelectorReport then {
						universeId = data.universeId,
					} else nil,

					onClose = function()
						dispatch(CloseCentralOverlay())
					end,
				}))

				if callback then
					callback(TileOverflowMenuItems.ReportExperience)
				end
			end,
			{
				dispatch,
				data.placeId,
				data.universeId,
				callback,
			}
		)
		else nil

	local result = React.useMemo(
		function()
			local list = {}

			if FFlagLuaAppContinueSortInstantPlay and data.availableMenuItems[TileOverflowMenuItems.GameDetails] then
				table.insert(list, {
					icon = "icons/actions/info",
					id = TileOverflowMenuItems.GameDetails,
					text = localizedStrings.gameDetails,
					onActivated = onActivated,
				})
			end

			if data.availableMenuItems[TileOverflowMenuItems.NotInterested] then
				table.insert(list, {
					icon = "icons/actions/block",
					id = TileOverflowMenuItems.NotInterested,
					text = localizedStrings.notInterested,
					onActivated = onActivated2,
				})
			end

			if data.availableMenuItems[TileOverflowMenuItems.WhyThisAd] then
				table.insert(list, {
					icon = "icons/actions/info",
					id = TileOverflowMenuItems.WhyThisAd,
					text = localizedStrings.whyThisAd,
					onActivated = onActivated3,
				})
			end

			if data.availableMenuItems[TileOverflowMenuItems.ReportAd] then
				table.insert(list, {
					icon = IconName.Flag,
					id = TileOverflowMenuItems.ReportAd,
					text = localizedStrings.reportAd,
					onActivated = onActivated4,
				})
			end

			if
				FFlagLuaAppEnableReportExperience
				and data.availableMenuItems[TileOverflowMenuItems.ReportExperience]
			then
				table.insert(list, {
					icon = IconName.Flag,
					id = TileOverflowMenuItems.ReportExperience,
					text = localizedStrings.reportExperience,
					onActivated = onActivated5,
				})
			end

			return list
		end,
		{
			if FFlagLuaAppContinueSortInstantPlay then onActivated else nil,
			onActivated2,
			localizedStrings,
			onActivated3,
			data.isSponsored,
			data.availableMenuItems,
			onActivated4,
			if FFlagLuaAppEnableReportExperience then onActivated5 else nil,
		}
	)

	return result
end

return useGameTileActions