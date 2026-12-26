local AbuseReportMenu = script:FindFirstAncestor("AbuseReportMenu")

local Constants = require(AbuseReportMenu.Components.Constants)
local Types = require(AbuseReportMenu.Components.Types)
local PlayerMenuActions = Constants.PlayerMenuActions

local function reportPersonUIStateReducer(p, data)
	local clone = table.clone(p)
	local kind = data.type
	if kind == PlayerMenuActions.UpdateAbuseReason then
		clone.abuseReason = data.abuseReason
	elseif kind == PlayerMenuActions.UpdateComment then
		clone.comment = data.comment
	elseif kind == PlayerMenuActions.UpdateMethodOfAbuse then
		clone.playerObjects = {}
		clone.abuseReason = nil
		clone.methodOfAbuse = data.methodOfAbuse
	elseif kind == PlayerMenuActions.UpdateAbuser then
		clone.allegedAbuserId = data.abuseId
		clone.allegedAbuser = data.abuser
	elseif kind == PlayerMenuActions.UpdatePlayerNameMap then
		clone.playerObjects = data.playerObjects
	elseif kind == PlayerMenuActions.SetVoiceEnabled then
		clone.isVoiceEnabled = data.enabled
	elseif kind == PlayerMenuActions.SetMenuOpenTimestamp then
		clone.menuOpenedUnixTimestampMilliseconds = data.timestamp
	elseif kind == PlayerMenuActions.ClearState then
		clone = table.clone(Constants.InitPersonUIState)
	elseif kind == PlayerMenuActions.SetShowModalSelector then
		clone.isModalSelectorShown = data.isShown
		clone.modalSelectorCellData = data.cellData
	elseif kind == PlayerMenuActions.SetPreselectedPlayer then
		clone.preselectedPlayer = data.player
	end
	return clone
end

return reportPersonUIStateReducer