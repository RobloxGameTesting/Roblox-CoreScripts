local InlineRichText = script:FindFirstAncestor("InlineRichText")
local parent = InlineRichText.Parent

local LinkType = require(InlineRichText.Enums.LinkType)
local default = require(parent.LinkingProtocol).LinkingProtocol.default

local list = {
	{
		isLinkType = function(text: string): boolean
			return string.match(text, "^https://") ~= nil
		end,
		type = LinkType.Http,
	},

	{
		isLinkType = function(p: string)
			local success, result = default:isURLRegistered(p):await()
			return success and result
		end,
		type = LinkType.LinkingProtocolRegistered,
	},

	{
		isLinkType = function(_: string): boolean
			return true
		end,
		type = LinkType.Default,
	},
}

local function getLinkType(p: string)
	for _, item in list do
		if item.isLinkType(p) then
			return item.type
		end
	end
	return LinkType.Default
end

return getLinkType