local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage
local SharedFlags = require(parent.SharedFlags)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrors = SduiCoreSystem.SduiErrors
local SduiLogger = SduiCoreSystem.SduiLogger
local SduiParseHelpers = SduiCoreSystem.SduiParseHelpers

local SduiLoadTimer = require(SduiSharedUtilities.SduiLoadTimer)
local fetchSduiTemplates = require(SduiSharedUtilities.fetchSduiTemplates)

local function makePrewarmTimerKey(experienceDetail: string): string -- 1 equivalent call inferred from this helper
	return `{experienceDetail}Prewarm`
end

local list = {
	{
		surfaceKeys = { AppPage.ExperienceDetail },
		timerKey = makePrewarmTimerKey(AppPage.ExperienceDetail), -- inferred equivalent call
		isEnabled = function()
			return SharedFlags.FFlagSduiEdpTemplatePrewarm
		end,
	},
}

local function prewarmSurface(p)
	local loadTimer = SduiLoadTimer.createLoadTimer(p.timerKey)
	loadTimer.start("preload")

	local sduiTemplates = fetchSduiTemplates({
		surfaceKeys = p.surfaceKeys,
		loadTimer = loadTimer,
	})

	local name = table.concat(p.surfaceKeys, ",")
	sduiTemplates:catch(function(err)
		SduiLogger.reportError(SduiErrors.SduiErrorType.FailedToPrewarmTemplates, {
			message = SduiParseHelpers.stringifyValue(err),
			name = name,
		}, name)
	end)

	return sduiTemplates
end

local function prewarmAppTemplatesOnLaunch()
	local result = {}
	for _, item in list do
		if item.isEnabled() then
			table.insert(result, prewarmSurface(item))
		end
	end
	return result
end

return prewarmAppTemplatesOnLaunch