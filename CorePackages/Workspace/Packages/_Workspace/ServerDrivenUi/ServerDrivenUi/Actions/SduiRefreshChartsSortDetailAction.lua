local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local Charts = require(parent.Charts)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)

local SduiActionType = SduiCoreSystem.SduiActionType
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local SduiLoadTimer = SduiSharedUtilities.SduiLoadTimer
local refreshChartsSortDetailGenre = Charts.refreshChartsSortDetailGenre

local function reportInvalidActionParams(p, message: string, propName: string?) -- 3 equivalent calls inferred from this helper
	p.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
		name = SduiActionType.RefreshChartsSortDetail,
		message = message,
		propName = propName,
	}, p.appPage)
end

local function SduiRefreshChartsSortDetailAction(p, _, p2)
	local actionParams = p and p.actionParams or nil
	if actionParams == nil then
		reportInvalidActionParams(p2, "Missing actionParams") -- inferred equivalent call
		return
	end
	assert(actionParams, "actionParams must exist")

	local configKey = p2.configKey
	if typeof(configKey) ~= "string" or configKey == "" then
		configKey = actionParams.configKey
	end
	if typeof(configKey) ~= "string" or configKey == "" then
		reportInvalidActionParams(p2, `Invalid or missing configKey: {configKey}`, "configKey") -- inferred equivalent call
		return
	end

	local selectedOption = actionParams.selectedOption
	if typeof(selectedOption) ~= "string" or selectedOption == "" then
		reportInvalidActionParams(p2, `Invalid or missing selectedOption: {selectedOption}`, "selectedOption") -- inferred equivalent call
		return
	end

	local loadTimer = SduiLoadTimer.createLoadTimer("ChartsSortDetail")
	loadTimer.start("refresh")

	local result = refreshChartsSortDetailGenre({
		configKey = configKey,
		selectedGenre = selectedOption,
		loadTimer = loadTimer,
	})
	if not result then
		return nil
	end
	result:finally(function()
		loadTimer.logRefreshComplete()
	end)
	return result
end

return SduiRefreshChartsSortDetailAction