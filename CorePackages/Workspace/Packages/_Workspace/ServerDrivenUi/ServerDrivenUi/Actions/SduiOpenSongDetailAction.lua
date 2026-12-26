local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local OpenSongDetail = require(parent.DiscoveryRouting).OpenSongDetail
local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiActionType = SduiCoreSystem.SduiActionType
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType

local function SduiOpenSongDetailAction(p, _, p2, _)
	local actionParams = p and p.actionParams or nil
	if actionParams == nil then
		p2.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.OpenSongDetail,
			message = "Missing actionParams",
		}, p2.appPage)
		return
	end

	assert(actionParams, "actionParams must exist")
	local songId = actionParams.songId
	if typeof(songId) ~= "string" or songId == "" then
		p2.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.OpenSongDetail,
			message = `Invalid or missing songId: {songId}`,
			propName = "songId",
		}, p2.appPage)
		return
	end

	p2.dependencies.dispatch(OpenSongDetail(songId))
end

return SduiOpenSongDetailAction