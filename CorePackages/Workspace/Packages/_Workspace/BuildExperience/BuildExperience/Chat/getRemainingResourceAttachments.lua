local BuildExperience = script:FindFirstAncestor("BuildExperience")

local FIntBuildChatMaxResourceAttachments = require(BuildExperience.Flags.FIntBuildChatMaxResourceAttachments)
local chatTypes = require(script.Parent.chatTypes)

local function getRemainingResourceAttachments(list): number
	return math.max(0, FIntBuildChatMaxResourceAttachments - #list)
end

return getRemainingResourceAttachments