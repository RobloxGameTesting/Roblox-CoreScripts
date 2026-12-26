local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local GameTile = require(parent.GameTile)
local Localization = require(parent.Localization)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local SharedFlags = require(parent.SharedFlags)

local SduiActionType = SduiCoreSystem.SduiActionType
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local activateGameNotInterested = GameTile.activateGameNotInterested
local getGameTileHiddenStore = GameTile.getGameTileHiddenStore
local localizeStrings = Localization.localizeStrings

local FFlagLuaAppNotInterestedMobileSnackbar = SharedFlags.FFlagLuaAppNotInterestedMobileSnackbar

local function reportInvalidParam(p, message: string, propName: string?) -- 3 equivalent calls inferred from this helper
	p.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
		name = SduiActionType.SetGameTileNotInterested,
		message = message,
		propName = propName,
	}, p.appPage)
end

local function SduiSetGameTileNotInterestedAction(p, _, value)
	local actionParams = if p then p.actionParams else nil
	if actionParams == nil then
		reportInvalidParam(value, "Missing actionParams") -- inferred equivalent call
		return
	end

	local universeId = actionParams.universeId
	if typeof(universeId) ~= "string" or universeId == "" then
		reportInvalidParam(value, "Missing or invalid actionParam: universeId", "universeId") -- inferred equivalent call
		return
	end

	local collectionId = actionParams.collectionId
	if typeof(collectionId) ~= "string" or collectionId == "" then
		reportInvalidParam(value, "Missing or invalid actionParam: collectionId", "collectionId") -- inferred equivalent call
		return
	end

	local localizedStrings = localizeStrings(value.dependencies.localization, {
		checkboxListTitle = "Feature.GameDetails.Message.HidingExperienceQuestion",
		dialogText = "Feature.GameDetails.Message.HelpImproveExperience",
		dialogTitle = "Feature.GameDetails.Label.ProvideFeedbackTitle",
		dontLikeGame = "Feature.GameDetails.Label.DontLikeGame",
		dontLikeImage = "Feature.GameDetails.Label.DontLikeImage",
		inappropriateContent = "Feature.GameDetails.Label.InappropriateContent",
		somethingElse = "Feature.GameDetails.Label.SomethingElse",
		suggestLessOften = FFlagLuaAppNotInterestedMobileSnackbar and "Feature.GameDetails.Message.SuggestLessOften"
			or nil,
		tooRepetitive = "Feature.GameDetails.Label.TooRepetitive",
	})

	local isSponsored = if typeof(actionParams.isSponsored) == "boolean" then actionParams.isSponsored else nil

	activateGameNotInterested({
		appPage = value.appPage,
		collectionId = collectionId,
		dispatch = value.dependencies.dispatch,
		isSponsored = isSponsored,
		localizedStrings = localizedStrings,
		networking = value.dependencies.networking,
		placeId = actionParams.placeId,
		setGameHidden = getGameTileHiddenStore(collectionId).setGameHidden,
		universeId = universeId,
	})
end

return SduiSetGameTileNotInterestedAction