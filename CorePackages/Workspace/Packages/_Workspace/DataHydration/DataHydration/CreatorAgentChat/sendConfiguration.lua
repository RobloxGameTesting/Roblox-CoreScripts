local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local acpSession = require(script.Parent.Types.acpSession)
local model = require(script.Parent.Types.model)
local FFlagBuildExperienceAdvancedPreviewSpecs = require(parent.SharedFlags).FFlagBuildExperienceAdvancedPreviewSpecs

local function capture(tier, options)
	assert(tier == "default" or tier == "advanced", "invalid model tier")
	local clone = if options ~= nil then table.clone(options) else nil
	if clone ~= nil then
		if clone.clientToolConfig ~= nil then
			local clone2 = table.clone(clone.clientToolConfig)
			clone2.tools = table.freeze(table.clone(clone2.tools))
			clone.clientToolConfig = table.freeze(clone2)
		end
		table.freeze(clone)
	end
	return table.freeze({ tier = tier, experiment = clone })
end

local function sameExperiment(a, b): boolean
	if a == nil or b == nil then
		return a == b
	end
	if a.specVersion ~= b.specVersion or a.runId ~= b.runId then
		return false
	end
	if FFlagBuildExperienceAdvancedPreviewSpecs and a.specName ~= b.specName then
		return false
	end
	local clientToolConfig = a.clientToolConfig
	local clientToolConfig2 = b.clientToolConfig
	if clientToolConfig == nil or clientToolConfig2 == nil then
		return clientToolConfig == clientToolConfig2
	end
	if clientToolConfig.mode ~= clientToolConfig2.mode or #clientToolConfig.tools ~= #clientToolConfig2.tools then
		return false
	end
	for k, tool in clientToolConfig.tools do
		if tool ~= clientToolConfig2.tools[k] then
			return false
		end
	end
	return true
end

return { capture = capture, sameExperiment = sameExperiment }