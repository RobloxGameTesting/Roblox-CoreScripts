local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local default = require(parent.ExternalContentSharingProtocol).ExternalContentSharingProtocol.default

local function copyLink(p)
	default:setClipboardText({
		context = p.context,
		text = p.url,
	})
end

return copyLink