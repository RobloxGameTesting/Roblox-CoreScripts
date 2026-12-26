local chatTypes = require(script.Parent.chatTypes)
local chatConstants = require(script.Parent.chatConstants)

local function getRemainingImageAttachments(list): number
	return math.max(0, chatConstants.MAX_IMAGE_ATTACHMENTS - #list)
end

return getRemainingImageAttachments