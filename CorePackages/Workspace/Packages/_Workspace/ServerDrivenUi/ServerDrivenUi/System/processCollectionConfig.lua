local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")

local parent = ServerDrivenUi.Parent
local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiBuilder = SduiCoreSystem.SduiBuilder
local SduiErrors = SduiCoreSystem.SduiErrors

local defineFastString = game:DefineFastString("SduiEagerProcessCollectionIds", "400000000")
local set = {}
for match in defineFastString:gmatch("(%w+)") do
	set[match] = true
end

local function processCollectionConfig(p, p2: string, p3)
	if not p2 or not set[tostring(p2)] then
		return p
	end
	local name = `{p3.appPage}-{p2}`
	local success, result = pcall(function()
		local eagerProcessedComponentConfig, message = SduiBuilder.tryCreateEagerProcessedComponentConfig(
			p,
			p3,
			name,
			{},
			true
		)
		if eagerProcessedComponentConfig then
			return message
		end
		error(message)
	end)

	if not success or not result then
		local result2 = if typeof(result) == "string" then result else ""
		p3.dependencies.logger.reportError(SduiErrors.SduiErrorType.FailedToEagerlyProcess, {
			name = name,
			message = `Failed to process collection config {result2}`,
		}, p3.appPage)
		return p
	end

	return result
end

return processCollectionConfig