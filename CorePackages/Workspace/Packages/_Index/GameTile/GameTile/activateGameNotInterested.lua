local HttpService = game:GetService("HttpService")

local GameTile = script:FindFirstAncestor("GameTile")
local parent = GameTile.Parent

local CentralOverlay = require(parent.CentralOverlay)
local Display = require(parent.Display)
local Foundation = require(parent.Foundation)
local Loggers = require(parent.Loggers)
local LoggingProtocol = require(parent.LoggingProtocol)
local Responsive = require(parent.Responsive)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local RobloxAppToastsRodux = require(parent.RobloxAppToastsRodux)
local SharedFlags = require(parent.SharedFlags)
local UserSignals = require(parent.UserSignals)

local AbuseVector = require(parent.GenericAbuseReporting.AbuseVector)
local CircleMinus = Foundation.Enums.IconName.CircleMinus
local CentralOverlayType = RobloxAppEnums.CentralOverlayType
local CloseCentralOverlay = CentralOverlay.Thunks.CloseCentralOverlay
local default = LoggingProtocol.default
local OpenDynamicAbuseReport = require(parent.GenericAbuseReporting.OpenDynamicAbuseReport)
local PostSendUserSignal = UserSignals.PostSendUserSignal
local SetCentralOverlay = CentralOverlay.Actions.SetCentralOverlay
local SetNetworkingErrorToast = RobloxAppToastsRodux.Thunks.SetNetworkingErrorToast
local UserSignalTypes = UserSignals.UserSignalTypes
local flaggedMutedError = Loggers.flaggedMutedError
local mutedError = Loggers.mutedError

local getGameTileHiddenStore = require(GameTile.HiddenGameTile.getGameTileHiddenStore)
local NotInterestedUserSignalTelemetryEventConfigs = require(GameTile.NotInterestedUserSignalTelemetryEventConfigs)
local sendNotInterestedFeedbackFormAnalytics = require(GameTile.sendNotInterestedFeedbackFormAnalytics)

local FFlagLuaAppMakeDisclaimerOptInForFeedbackForm = SharedFlags.FFlagLuaAppMakeDisclaimerOptInForFeedbackForm
local FFlagLuaAppNotInterestedFeedbackFormTelemetry = SharedFlags.FFlagLuaAppNotInterestedFeedbackFormTelemetry
local FFlagLuaAppNotInterestedTileFeedbackButton = SharedFlags.FFlagLuaAppNotInterestedTileFeedbackButton
local FFlagLuaAppNotInterestedFeedbackShuffleOptions = SharedFlags.FFlagLuaAppNotInterestedFeedbackShuffleOptions
local FFlagLuaAppNotInterestedMobileSnackbar = SharedFlags.FFlagLuaAppNotInterestedMobileSnackbar

local function shuffleCheckboxItems(checkboxItems)
	local result = {}
	local list = {}
	for _, checkboxItem in checkboxItems do
		table.insert(if checkboxItem.triggersOtherTextbox then list else result, checkboxItem)
	end
	local random = Random.new()
	for i = #result, 2, -1 do
		local integer = random:NextInteger(1, i)
		result[i], result[integer] = result[integer], result[i]
	end
	table.move(list, 1, #list, #result + 1, result)
	return result
end

local function sendFeedbackFormAnalytics(p: string, universeId: string, sortId: string, actionType: string) -- 3 equivalent calls inferred from this helper
	if not FFlagLuaAppNotInterestedFeedbackFormTelemetry then
		return
	end
	sendNotInterestedFeedbackFormAnalytics({
		universeId = universeId,
		sortId = sortId,
		actionType = actionType,
	}, p)
end

local function onFeedbackFormClosed(flag: boolean?, appPage: string, universeId: string, collectionId: string) -- 1 equivalent call inferred from this helper
	if flag then
		return
	end
	sendFeedbackFormAnalytics(appPage, universeId, collectionId, "NotInterestedFeedbackFormClosedWithoutSubmit") -- inferred equivalent call
end

local function onFeedbackFormSubmitted(
	byId,
	textResponse: string,
	checkboxItems,
	productSurface: string,
	topicId: string,
	dispatch,
	networking,
	targetId: string?,
	isSponsored: boolean?,
	id: string,
	fn
)
	local Game = if isSponsored then UserSignalTypes.AssetType.SponsoredGame else UserSignalTypes.AssetType.Game
	local items = {}
	local flag = false
	for _, checkboxItem in checkboxItems do
		local selected = byId[checkboxItem.id] or false
		table.insert(items, {
			id = checkboxItem.id,
			selected = selected,
		})
		if checkboxItem.id == UserSignalTypes.NotInterestedFeedbackItem.InappropriateContent and selected then
			flag = true
		end
	end

	if flag then
		if targetId == nil or targetId == "" then
			flaggedMutedError("NotInterestedReportPlaceIdMissing", "Place report opened without a place id")
		else
			dispatch(OpenDynamicAbuseReport({
				abuseVector = AbuseVector.Place,
				targetId = targetId,
				onClose = function()
					dispatch(CloseCentralOverlay())
				end,
			}))
		end
	end

	local success, result = pcall(function()
		local result = PostSendUserSignal(networking, {
			stringValue = HttpService:JSONEncode({
				formId = UserSignalTypes.NotInterestedFeedbackFormId.NotInterestedFeedback1,
				titleId = UserSignalTypes.NotInterestedFeedbackFormTitleId.WhyHideExperience,
				textResponse = textResponse,
				items = items,
			}),
		}, {
			id = id,
			assetType = Game,
			signalOrigin = {
				productSurface = productSurface,
				topicId = topicId,
				subIds = { topicId },
			},
		}, UserSignalTypes.SignalValueType.String, UserSignalTypes.SignalType.NotInterestedFeedback)
		if FFlagLuaAppNotInterestedTileFeedbackButton and fn then
			result = result:andThen(function()
				local gameTileHiddenStore = getGameTileHiddenStore(topicId)
				if gameTileHiddenStore.getFeedbackOpeners(false)[id] == fn then
					gameTileHiddenStore.setGameFeedbackOpener(id, nil)
				end
			end)
		end

		result:catch(function(networkingErrorToast)
			dispatch(SetNetworkingErrorToast(networkingErrorToast))
			default:logRobloxTelemetryCounter(
				NotInterestedUserSignalTelemetryEventConfigs.NotInterestedUserSignalFailed,
				1
			)
		end)
	end)
	if not success then
		mutedError(result)
	end
	sendFeedbackFormAnalytics(productSurface, id, topicId, "NotInterestedFeedbackFormSubmitted") -- inferred equivalent call
end

local function activateGameNotInterested(data): boolean
	local appPage = data.appPage
	if not appPage then
		default:logRobloxTelemetryCounter(
			NotInterestedUserSignalTelemetryEventConfigs.NotInterestedMissingAppPage,
			1
		)
		data.dispatch(SetNetworkingErrorToast())
		return false
	end

	local collectionId = data.collectionId
	local dispatch = data.dispatch
	local networking = data.networking
	local placeId = data.placeId
	local universeId = data.universeId
	local Game = if data.isSponsored then UserSignalTypes.AssetType.SponsoredGame else UserSignalTypes.AssetType.Game

	local localizedStrings = data.localizedStrings
	local checkboxItems = {
		{
			id = UserSignalTypes.NotInterestedFeedbackItem.TooRepetitive,
			text = localizedStrings.tooRepetitive,
		},
		{
			id = UserSignalTypes.NotInterestedFeedbackItem.DontLikeGame,
			text = localizedStrings.dontLikeGame,
		},
		{
			id = UserSignalTypes.NotInterestedFeedbackItem.DontLikeImage,
			text = localizedStrings.dontLikeImage,
		},
		{
			id = UserSignalTypes.NotInterestedFeedbackItem.InappropriateContent,
			text = localizedStrings.inappropriateContent,
		},
		{
			id = UserSignalTypes.NotInterestedFeedbackItem.SomethingElse,
			text = localizedStrings.somethingElse,
			triggersOtherTextbox = true,
		},
	}
	if FFlagLuaAppNotInterestedFeedbackShuffleOptions then
		checkboxItems = shuffleCheckboxItems(checkboxItems)
	end

	data.setGameHidden(universeId, true)
	local fn
	local feedbackFormProps = {
		dialogTitle = localizedStrings.dialogTitle,
		dialogText = localizedStrings.dialogText,
		checkboxListTitle = localizedStrings.checkboxListTitle,
		checkboxItems = checkboxItems,
		onSubmit = function(p, textResponse)
			onFeedbackFormSubmitted(
				p,
				textResponse,
				checkboxItems,
				appPage,
				collectionId,
				dispatch,
				networking,
				placeId,
				data.isSponsored,
				universeId,
				if FFlagLuaAppNotInterestedTileFeedbackButton then fn else nil
			)
		end,
		onClose = if FFlagLuaAppNotInterestedFeedbackFormTelemetry
			then function(p)
				onFeedbackFormClosed(p, appPage, universeId, collectionId) -- inferred equivalent call
			end
			else nil,

		showTermsOfUseDisclaimer = if FFlagLuaAppMakeDisclaimerOptInForFeedbackForm then false else nil,
	}

	local onToastActivated = if FFlagLuaAppNotInterestedFeedbackFormTelemetry
		then function()
			sendFeedbackFormAnalytics(appPage, universeId, collectionId, "NotInterestedFeedbackFormOpened") -- inferred equivalent call
		end
		else nil

	if FFlagLuaAppNotInterestedTileFeedbackButton then
		fn = function()
			if FFlagLuaAppNotInterestedFeedbackFormTelemetry and onToastActivated then
				task.spawn(onToastActivated)
			end
			dispatch(SetCentralOverlay(CentralOverlayType.CheckboxFeedbackFormModal, feedbackFormProps))
		end
		getGameTileHiddenStore(collectionId).setGameFeedbackOpener(universeId, fn)
	else
		dispatch(SetCentralOverlay(CentralOverlayType.ProvideFeedbackToast, {
			feedbackFormProps = feedbackFormProps,
			toastIcon = CircleMinus,
			onToastActivated = onToastActivated,
		}))
	end
	local fn2
	if FFlagLuaAppNotInterestedMobileSnackbar and localizedStrings.suggestLessOften then
		local viewportSize = Display.GetDisplayStore(false).getViewportSize(false)
		local preferredInputType = Responsive.GetInputModeStore(false).getPreferredInputType(false)
		if Responsive.getIsCompactTouch(viewportSize, preferredInputType) then
			local arguments = {
				feedbackFormProps = feedbackFormProps,
				hideToastButton = true,
				toastIcon = Foundation.Enums.IconName.CircleCheck,
				toastTitle = localizedStrings.suggestLessOften,
			}
			dispatch(SetCentralOverlay(CentralOverlayType.ProvideFeedbackToast, arguments))
			fn2 = function()
				dispatch(function(object)
					if object:getState().CentralOverlay.Arguments == arguments then
						object:dispatch(CloseCentralOverlay())
					end
				end)
			end
		end
	end

	local success, result = pcall(function()
		PostSendUserSignal(
			networking,
			{ boolValue = true },
			{
				id = universeId,
				assetType = Game,
				signalOrigin = {
					productSurface = appPage,
					topicId = collectionId,
					subIds = { collectionId },
				},
			},
			UserSignalTypes.SignalValueType.Bool,
			UserSignalTypes.SignalType.NotInterested
		):catch(
			function(networkingErrorToast)
				data.setGameHidden(universeId, false)
				if FFlagLuaAppNotInterestedTileFeedbackButton then
					getGameTileHiddenStore(collectionId).setGameFeedbackOpener(universeId, nil)
				end
				if FFlagLuaAppNotInterestedMobileSnackbar and fn2 then
					fn2()
				end
				dispatch(SetNetworkingErrorToast(networkingErrorToast))
				default:logRobloxTelemetryCounter(
					NotInterestedUserSignalTelemetryEventConfigs.NotInterestedUserSignalFailed,
					1
				)
			end
		)
	end)
	if not success then
		data.setGameHidden(universeId, false)
		if FFlagLuaAppNotInterestedTileFeedbackButton then
			getGameTileHiddenStore(collectionId).setGameFeedbackOpener(universeId, nil)
		end
		if FFlagLuaAppNotInterestedMobileSnackbar and fn2 then
			fn2()
		end
		mutedError(result)
	end

	return true
end

return activateGameNotInterested