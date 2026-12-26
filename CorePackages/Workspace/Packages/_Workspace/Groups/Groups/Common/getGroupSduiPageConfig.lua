local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent

local Http = require(parent.Http)
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

local FFlagEnableGroupSidebarSdui = require(parent.SharedFlags).FFlagEnableGroupSidebarSdui
local FFlagEnableGroupHeader = require(parent.SharedFlags).FFlagEnableGroupHeader
local FFlagSduiAlwaysCacheWithIdentifier = require(parent.SharedFlags).FFlagSduiAlwaysCacheWithIdentifier

local function groupsApi(path: string) -- 5 equivalent calls inferred from this helper
	return UrlBuilder.new({ base = Http.Url.GROUPS_URL, path = path })
end

local pages = table.freeze({
	overview = table.freeze({
		surfaceKey = "OverviewPane",
		buildUrl = groupsApi("v1/groups/{groupId}/pages/overview"), -- inferred equivalent call
		configKey = "Groups-OverviewPane-{viewer}-{groupId}",
		requiresGroupId = true,
		protoModule = "group_overview_page",
		protoMessage = "GroupOverviewPage",

		requestContentType = if FFlagEnableGroupSidebarSdui then nil else "Proto",
		allowNoConfigsBuilt = true,
		keepsSavedPage = true,

		clearsSavedPageWhenEmpty =
			if FFlagEnableGroupHeader and not FFlagSduiAlwaysCacheWithIdentifier then true else nil,
		pagesExperiences = true,
	}),

	sidebar = table.freeze({
		surfaceKey = "GroupSidebar",
		buildUrl = groupsApi("v1/groups/pages/sidebar"), -- inferred equivalent call
		configKey = "Groups-GroupSidebar-{viewer}-{presentation}-{groupId}",
		requiresGroupId = false,
		protoModule = "group_sidebar_page",
		protoMessage = "GroupSidebarPage",
		hasPresentation = true,
		cacheSingleEntryWithIdentifier = true,
		keepsSavedPage = true,
		replacesSavedEntries = true,
	}),

	sidebarSection = table.freeze({
		surfaceKey = "GroupSidebarSection",
		buildUrl = groupsApi("v1/groups/{groupId}/pages/sidebar-section"), -- inferred equivalent call
		configKey = "Groups-GroupSidebarSection-{viewer}-{groupId}",
		requiresGroupId = true,
		protoModule = "group_sidebar_section_page",
		protoMessage = "GroupSidebarSectionPage",
		keepsSavedPage = true,
	}),

	header = table.freeze({
		surfaceKey = "GroupHeader",
		buildUrl = groupsApi("v1/groups/{groupId}/pages/header"), -- inferred equivalent call
		configKey = "Groups-GroupHeader-{viewer}-{groupId}",
		requiresGroupId = true,
		protoModule = "group_header_page",
		protoMessage = "GroupHeaderPage",

		cacheSingleEntryWithIdentifier = if FFlagEnableGroupHeader then true else nil,
		keepsSavedPage = true,
		replacesSavedEntries = if FFlagEnableGroupHeader then true else nil,
	}),

	members = table.freeze({
		surfaceKey = "GroupMembers",
		buildUrl = groupsApi("v1/groups/{groupId}/pages/members"), -- inferred equivalent call
		configKey = "Groups-GroupMembers-{viewer}-{groupId}-{role}",
		requiresGroupId = true,
		protoModule = "group_members_page",
		protoMessage = "GroupMembersPage",
		allowNoConfigsBuilt = true,
		keepsSavedPage = true,

		clearsSavedPageWhenEmpty = if FFlagSduiAlwaysCacheWithIdentifier then nil else true,
		pagesMembers = true,
	}),
})

local function isValidGroupId(p): boolean -- 2 equivalent calls inferred from this helper
	return p ~= nil and string.match(tostring(p), "^[1-9]%d*$") ~= nil
end

local function getGroupSduiPageConfig(page: string, kind: string, p, value: string?, p2)
	local page2 = pages[page]
	if p == nil and page2.requiresGroupId or p ~= nil and not isValidGroupId(p) then -- inferred equivalent call
		return nil
	end

	local text = if page2.pagesMembers and p2 ~= nil then tostring(p2) else nil
	if text ~= nil and not isValidGroupId(text) then -- inferred equivalent call
		return nil
	end
	local groupId = if p ~= nil then tostring(p) else nil
	local presentation = if page2.hasPresentation then value or "expanded" else nil
	local replacement = {
		viewer = kind == "" and "unknown" or kind,
		groupId = groupId or "primary",
	}
	if presentation then
		replacement.presentation = presentation
	end
	if page2.pagesMembers then
		replacement.role = text or "default"
	end
	local configKey = string.gsub(page2.configKey, "{(%a+)}", replacement)
	return {
		page = page,
		surfaceKey = page2.surfaceKey,
		configKey = configKey,
		url = page2.buildUrl({ groupId = groupId }),
		groupId = groupId,
		presentation = presentation,
		roleSetId = text,
	}
end

return table.freeze({
	getGroupSduiPageConfig = getGroupSduiPageConfig,
	isValidGroupId = isValidGroupId,
	pages = pages,
})