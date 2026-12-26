local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local MomentsTypes = require(parent.MomentsTypes)

return {
	Moment = "moment",
	PlusReferral = "plusReferral",
	Unhandled = "unhandled",
	Invalid = "invalid",
}