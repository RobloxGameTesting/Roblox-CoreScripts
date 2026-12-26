local chatTypes = require(script.Parent.chatTypes)

local function getResourceAttachmentStatus(p)
	return if p.type == "resource" and p.loadStatus ~= nil then p.loadStatus else "Ready"
end

return getResourceAttachmentStatus