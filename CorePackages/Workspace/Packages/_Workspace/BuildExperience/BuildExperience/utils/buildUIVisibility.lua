local BuildExperience = script:FindFirstAncestor("BuildExperience")
local FFlagReportBuildUIVisibility = require(BuildExperience.Flags.FFlagReportBuildUIVisibility)

local ssMetabuiLua = game:GetEngineFeature("SSMetabuiLua")

local function getSafetyService() -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		return game:GetService("SafetyService")
	end)
	return if success then result else nil
end

local function createBuildUIVisibility(safetyService)
	local count = 0

	local function acquire()
		count += 1
		if count ~= 1 or safetyService == nil then
			return
		end

		pcall(function()
			safetyService:ReportBuildUIOpen()
		end)
	end

	local function release()
		if count == 0 then
			return
		end

		count -= 1
		if count ~= 0 or safetyService == nil then
			return
		end

		pcall(function()
			safetyService:ReportBuildUIClose()
		end)
	end

	local function getOpenPanelCountForTests()
		return count
	end

	return {
		acquire = acquire,
		release = release,
		getOpenPanelCountForTests = getOpenPanelCountForTests,
	}
end

local safetyService
if FFlagReportBuildUIVisibility and ssMetabuiLua then
	safetyService = getSafetyService() -- inferred equivalent call
end

local buildUIVisibility = createBuildUIVisibility(safetyService)

return {
	acquire = buildUIVisibility.acquire,
	release = buildUIVisibility.release,
	getOpenPanelCountForTests = buildUIVisibility.getOpenPanelCountForTests,
	createForTests = createBuildUIVisibility,
}