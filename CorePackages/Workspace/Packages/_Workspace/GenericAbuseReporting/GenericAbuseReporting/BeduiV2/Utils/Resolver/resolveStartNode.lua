local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")

local AbuseSheetFlowTypes = require(GenericAbuseReporting.BeduiV2.Hooks.AbuseSheetFlow.AbuseSheetFlowTypes)
local configResolvers = require(script.Parent.configResolvers)

local function resolveStartNode(node)
	if node.startNode == nil or node.startNode == "" then
		return "root"
	end

	local config = configResolvers.resolveConfig(node.startNode, {
		attribute = node.attributes or {},
		resources = {},
		store = {},
	})

	if type(config) == "string" then
		return config
	end
	return "root"
end

return {
	resolveStartNode = resolveStartNode,
	DEFAULT_START_NODE_ID = "root",
}