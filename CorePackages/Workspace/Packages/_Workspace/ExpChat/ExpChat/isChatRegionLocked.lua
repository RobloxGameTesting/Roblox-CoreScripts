local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local UniversalAppPolicy = require(parent.UniversalAppPolicy)

return function(): boolean
	return UniversalAppPolicy.getAppFeaturePolicies().getExperienceChatAvailability() == "regionLocked"
end