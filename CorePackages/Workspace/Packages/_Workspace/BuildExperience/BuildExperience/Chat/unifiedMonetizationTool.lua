local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local SharedFlags = require(parent.SharedFlags)
local FFlagBuildExperienceManageDevProduct = require(BuildExperience.Flags.FFlagBuildExperienceManageDevProduct)

local isEnabled = SharedFlags.FFlagBuildExperienceManageMonetizationTool and FFlagBuildExperienceManageDevProduct

local kinds = {}
local toolsByKind = {}
local localToolDefinition
if isEnabled then
	local studioManageMonetizationTool = CreatorAgentChat.StudioManageMonetizationTool
	local byKind = {
		developerProduct = true,
		gamePass = SharedFlags.FFlagBuildExperienceManageGamePass,
		subscription = SharedFlags.FFlagBuildExperienceManageSubscription,
	}
	for _, kind in studioManageMonetizationTool.KINDS do
		if byKind[kind] then
			table.insert(kinds, kind)
			toolsByKind[kind] = studioManageMonetizationTool.forKind(kind, byKind)
		end
	end
	localToolDefinition = studioManageMonetizationTool.createLocalToolDefinition(kinds)
end

return {
	isEnabled = isEnabled,
	toolsByKind = toolsByKind,
	localToolDefinition = localToolDefinition,
}