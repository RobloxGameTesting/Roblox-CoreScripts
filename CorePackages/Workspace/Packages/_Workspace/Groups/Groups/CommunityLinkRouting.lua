local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage
local NavigationRodux = require(parent.NavigationRodux)
local UrlBase = require(parent.UrlBuilder).UrlBase

local CommunityListRouting = require(Groups.CommunityListRouting)

local function shouldOpenInCommunities(groupId: string?) -- 3 equivalent calls inferred from this helper
	return CommunityListRouting.isValidGroupId(groupId) and CommunityListRouting.getShouldUseLuaCommunityList()
end

local function getCurrentRoute(url) -- 2 equivalent calls inferred from this helper
	local item = if url then url[#url] else nil
	return item, if item then item[#item] else nil
end

local function communityPostsPage(groupId: string) -- 2 equivalent calls inferred from this helper
	return {
		name = AppPage.Groups,
		extraProps = {
			groupId = groupId,
			expandedBranch = "posts",
			enterFrom = "direct",
		},
	}
end

local function communityPage(groupId: string, source: string?, onClose) -- 3 equivalent calls inferred from this helper
	return {
		name = AppPage.Groups,
		extraProps = {
			groupId = groupId,
			source = source,
			enterFrom = "direct",
			onClose = onClose,
		},
	}
end

local function getWebViewUrl(p) -- 3 equivalent calls inferred from this helper
	local detail = p.detail
	return if type(detail) == "string" and string.match(string.lower(detail), "^https?://") then detail else nil
end

local function getWebViewCommunity(webViewUrl: string?)
	if webViewUrl == nil then
		return nil, nil
	end
	local lowerWebViewUrl = string.lower(webViewUrl)
	local text = string.match(lowerWebViewUrl, "^[^#?]*")
	return
		string.match(text, "/communities/(%d+)") or string.match(text, "/groups/(%d+)"),
		string.match(lowerWebViewUrl, "#.*")
end

local function replaceWebView(currentRoute, text: string, p)
	local webViewUrl = getWebViewUrl(currentRoute[#currentRoute]) -- inferred equivalent call

	if webViewUrl and string.lower(webViewUrl) == string.lower(text) then
		return {}
	end
	local v = table.move(currentRoute, 1, #currentRoute - 1, 1, {})
	return p.routePagesOverCurrentHistory({ history = { v } }, { p.communityWebPage(text) }, AppPage.Home)
end

local function isPostsPath(text: string): boolean -- 1 equivalent call inferred from this helper
	local start = string.find(text, "#!")
	if start == nil then
		return false
	end
	local result = string.match(string.lower(string.sub(text, start + 2)), "^/([^/?#]*)")
	return result == "forums" or result == "announcements"
end

local function openFromWebView(groupId: string, text: string, items, list, p)
	local currentRoute, v = getCurrentRoute(list) -- inferred equivalent call
	if currentRoute == nil or v == nil or not p.isWebViewPage(v) or next(items) ~= nil then
		return nil
	end
	local webViewUrl = getWebViewUrl(v) -- inferred equivalent call
	local webViewCommunity, v2 = getWebViewCommunity(webViewUrl)
	local flag = webViewCommunity == groupId
	local text2 = `{UrlBase.new("www")}/communities/{groupId}{text}`

	if flag and v2 and v2 ~= "#!/about" and not string.find(text, "#", 1, true) then
		return replaceWebView(currentRoute, text2 .. v2, p)
	elseif not shouldOpenInCommunities(groupId) then -- inferred equivalent call
		return replaceWebView(currentRoute, `{string.match(text2, "^[^#]*")}#!/`, p)
	end
	local entry = currentRoute[#currentRoute - 1]

	local source
	if flag then
		source = if entry and p.isWebViewPage(entry) then getWebViewUrl(entry) else nil -- inferred equivalent call
	else
		source = webViewUrl or text2
	end

	if entry and entry.name == AppPage.Groups then
		local list2 = table.move(currentRoute, 1, #currentRoute - 2, 1, {})
		if #list2 == 0 then
			table.insert(list2, { name = AppPage.Home })
		end

		local onClose = if entry.extraProps then entry.extraProps.onClose else nil
		table.insert(list2, communityPage(groupId, source, onClose)) -- inferred equivalent call
		return { list2 }
	end

	local v3 = if flag then table.move(currentRoute, 1, #currentRoute - 1, 1, {}) else currentRoute
	return p.routePagesOverCurrentHistory(
		{ history = { v3 } },
		{ communityPage(groupId, source) }, -- inferred equivalent call
		AppPage.Home
	)
end

local function openTabOverCommunities(groupId: string, text: string, p: string, history, p2)
	local _, v = getCurrentRoute(history) -- inferred equivalent call
	if history and v and v.name == AppPage.Groups then
		return p2.routePagesOverCurrentHistory({ history = history }, { p2.communityWebPage(p) }, AppPage.Home)
	elseif isPostsPath(text) and shouldOpenInCommunities(groupId) then -- inferred equivalent call
		return {
			{
				{ name = AppPage.Home },
				communityPostsPage(groupId), -- inferred equivalent call
				p2.communityWebPage(p),
			},
		}
	end
	return nil
end

local function openFromGroupLink(groupId: string?, p: string, flag: boolean, kind: string?, p2)
	if groupId == nil or not shouldOpenInCommunities(groupId) then -- inferred equivalent call
		return nil
	end

	if flag then
		return {
			{
				{ name = AppPage.Home },
			},
			{
				{ name = AppPage.Home },
				communityPostsPage(groupId), -- inferred equivalent call
				p2.communityWebPage(p),
			},
		}
	end

	return {
		{
			{ name = AppPage.Home },
		},
		{
			{ name = AppPage.Home },
			communityPage(groupId, if kind and kind ~= "" then kind else nil), -- inferred equivalent call
		},
	}
end

return {
	openFromWebView = openFromWebView,
	openTabOverCommunities = openTabOverCommunities,
	openFromGroupLink = openFromGroupLink,
}