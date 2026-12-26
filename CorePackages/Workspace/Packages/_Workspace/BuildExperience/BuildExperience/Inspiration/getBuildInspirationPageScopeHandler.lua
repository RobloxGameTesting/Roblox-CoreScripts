local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType

local function getBuildInspirationPageScopeHandler(data, p: string, name: string)
	local configKey = data.configKey
	local v = if configKey then SduiCoreSystem.getSduiClientPageScope(configKey).get(p) else nil
	if typeof(v) ~= "function" then
		data.dependencies.logger.reportError(SduiErrorType.FailedToExecuteAction, {
			name = name,
			message = `No {p} handler for page {configKey}`,
		}, data.appPage)
		return nil
	end
	return v
end

return getBuildInspirationPageScopeHandler