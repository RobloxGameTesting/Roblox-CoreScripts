local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local GameTile = require(parent.GameTile)
local SduiCoreSystem = require(parent.SduiCoreSystem)

local SduiActionType = SduiCoreSystem.SduiActionType
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local getGameTileHiddenStore = GameTile.getGameTileHiddenStore

local FFlagLuaAppNotInterestedTileFeedbackButton = require(parent.SharedFlags).FFlagLuaAppNotInterestedTileFeedbackButton

local function reportInvalidParam(p, message: string, propName: string?) -- 3 equivalent calls inferred from this helper
	p.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
		name = SduiActionType.OpenGameNotInterestedFeedback,
		message = message,
		propName = propName,
	}, p.appPage)
end

local function SduiOpenGameNotInterestedFeedbackAction(p, _, p2)
	local actionParams = if p then p.actionParams else nil
	if actionParams == nil then
		reportInvalidParam(p2, "Missing actionParams") -- inferred equivalent call
		return
	end

	local universeId = actionParams.universeId
	if typeof(universeId) ~= "string" or universeId == "" then
		reportInvalidParam(p2, "Missing or invalid actionParam: universeId", "universeId") -- inferred equivalent call
		return
	end

	local collectionId = actionParams.collectionId
	if typeof(collectionId) ~= "string" or collectionId == "" then
		reportInvalidParam(p2, "Missing or invalid actionParam: collectionId", "collectionId") -- inferred equivalent call
		return
	end

	if FFlagLuaAppNotInterestedTileFeedbackButton then
		local gameTileHiddenStore = getGameTileHiddenStore(collectionId)
		local flag = gameTileHiddenStore.getHiddenGames(false)[universeId] == true
		local feedbackOpener = gameTileHiddenStore.getFeedbackOpeners(false)[universeId]
		if flag and feedbackOpener then
			feedbackOpener()
		end
	end
end

return SduiOpenGameNotInterestedFeedbackAction