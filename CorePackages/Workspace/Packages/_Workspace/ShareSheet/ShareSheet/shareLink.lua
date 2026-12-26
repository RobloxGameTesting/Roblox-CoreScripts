local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local default = require(parent.ExternalContentSharingProtocol).ExternalContentSharingProtocol.default

local function shareLink(p)
	default:shareUrl({
		context = p.context,
		url = p.url,
	})
end

return shareLink