local AmpV2Wizard = script:FindFirstAncestor("AmpV2Wizard")

local Types = require(AmpV2Wizard.Types)
local createVpcNode = require(AmpV2Wizard.Nodes.createVpcNode)

local ParentConsent = createVpcNode("ParentConsent")
local ParentLink = createVpcNode("ParentLink")

local function RemoteParentRequestNode(node)
	local action = node.props.action or "ParentLink"
	if action == "ParentConsent" then
		return ParentConsent(node)
	end
	return ParentLink(node)
end

return RemoteParentRequestNode