local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local FFlagEnableGroupWebViewAppParam = require(Groups.Flags.FFlagEnableGroupWebViewAppParam)
local constants = require(Groups.Common.constants)

local urlBuilder = UrlBuilder.fromString("www:communities/{groupId}#!/{tab}")
local urlBuilder2 = UrlBuilder.fromString("www:communities/{groupId}")

local function getGroupTabUrl(groupId: string, tab: string?)
	if tab then
		local result = urlBuilder({ groupId = groupId, tab = tab })
		return if FFlagEnableGroupWebViewAppParam then result .. constants.WEB_APP_VIEW_PARAM else result
	end
	return urlBuilder2({ groupId = groupId })
end

return getGroupTabUrl