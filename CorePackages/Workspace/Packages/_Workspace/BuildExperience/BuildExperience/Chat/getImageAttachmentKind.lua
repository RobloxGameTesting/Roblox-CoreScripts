local chatTypes = require(script.Parent.chatTypes)

local function getImageAttachmentKind(p): string
	return p.capture ~= nil and "Capture" or "Photo"
end

return getImageAttachmentKind