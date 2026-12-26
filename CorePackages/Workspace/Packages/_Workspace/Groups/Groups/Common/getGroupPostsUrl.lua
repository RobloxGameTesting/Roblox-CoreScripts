local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local FFlagEnableGroupWebViewAppParam = require(Groups.Flags.FFlagEnableGroupWebViewAppParam)

local constants = require(Groups.Common.constants)

local urlBuilder = UrlBuilder.fromString("www:communities/{groupId}#!/forums/{category}")

local function getGroupPostsUrl(groupId: string, p: string)
	local result = urlBuilder({ groupId = groupId, category = `category-{p}` })
	return if FFlagEnableGroupWebViewAppParam then result .. constants.WEB_APP_VIEW_PARAM else result
end

return getGroupPostsUrl