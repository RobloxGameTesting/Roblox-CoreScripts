local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent

local Dash = require(parent.Dash)
local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)
local FFlagEnableGroupMembersSduiPage = require(parent.SharedFlags).FFlagEnableGroupMembersSduiPage

local GroupsRoutes = require(Groups.Navigation.GroupsRoutes)
local EventNames = require(script.Parent.EventNames)

local formatRulesForAdditionalInfo = table.freeze({
	groupId = Dash.identity,
	sessionId = Dash.identity,
	locationTab = Dash.identity,
	pageRoute = Dash.identity,
	enterFrom = Dash.identity,
	clickTargetId = Dash.identity,
})

local function groupHomepageClick(clickTargetType: string) -- 5 equivalent calls inferred from this helper
	return {
		context = "groupHomepage",
		eventType = "groupPageClickEvent",
		additionalInfo = { clickTargetType = clickTargetType },
		formatRulesForAdditionalInfo = formatRulesForAdditionalInfo,
	}
end

local v = {
	pageRoute = true,
	groupId = true,
	locationTab = true,
	sessionId = true,
}

local function sessionFields(items) -- 3 equivalent calls inferred from this helper
	local clone = table.clone(v)
	for _, item in items do
		clone[item] = true
	end
	return clone
end

return {
	[EventNames.GroupsListCreateGroupClicked] = {
		context = "myGroups",
		eventType = "groupPageClickEvent",
		additionalInfo = { clickTargetType = "createGroup" },
	},

	[EventNames.GroupsListPageExposure] = {
		context = "myGroups",
		eventType = "groupPageExposureEvent",
		additionalInfo = { exposureType = "myGroups" },
	},

	[EventNames.GroupHeaderJoinClicked] = groupHomepageClick("joinGroup"), -- inferred equivalent call
	[EventNames.GroupHeaderDetailsExpanded] = groupHomepageClick("expandDetails"), -- inferred equivalent call
	[EventNames.GroupHeaderOverflowMenuOpened] = groupHomepageClick("overflowMenu"), -- inferred equivalent call
	[EventNames.GroupHeaderOverflowMenuItemClicked] = groupHomepageClick("overflowMenuItem"), -- inferred equivalent call
	[EventNames.CommunitySessionStart] = {
		context = GroupsRoutes.GroupOverviewPane,
		eventType = "cmntySessionStart",
		formatRulesForAdditionalInfo = sessionFields({ "enterFrom" }), -- inferred equivalent call
	},

	[EventNames.CommunitySessionEnd] = {
		context = GroupsRoutes.GroupOverviewPane,
		eventType = "cmntySessionEnd",
		formatRulesForAdditionalInfo = sessionFields({ "sessionDuration" }), -- inferred equivalent call
	},

	[EventNames.CommunityActivityTimeSlice] = {
		context = GroupsRoutes.GroupOverviewPane,
		eventType = "cmntyActivityTimeSlice",
		formatRulesForAdditionalInfo = sessionFields({ "sequenceNumber", "timeSinceLastAction" }), -- inferred equivalent call
	},

	[EventNames.CommunitySidebarPageExposure] = {
		context = "communitySidebar",
		eventType = "groupPageExposureEvent",
		additionalInfo = {
			exposureType = "communitySidebar",
			groupId = 0,
			locationTab = "sidebar",
			pageRoute = "/sidebar",
		},
		formatRulesForAdditionalInfo = { sessionId = Dash.identity },
	},

	[EventNames.CommunitySidebarSessionStart] = {
		context = "communitySidebar",
		eventType = "cmntySessionStart",
		additionalInfo = {
			groupId = 0,
			locationTab = "sidebar",
			pageRoute = "/sidebar",
		},
		formatRulesForAdditionalInfo = {
			sessionId = Dash.identity,
			enterFrom = Dash.identity,
		},
	},

	[EventNames.CommunitySidebarSessionEnd] = {
		context = "communitySidebar",
		eventType = "cmntySessionEnd",
		additionalInfo = {
			groupId = 0,
			locationTab = "sidebar",
			pageRoute = "/sidebar",
		},
		formatRulesForAdditionalInfo = {
			sessionId = Dash.identity,
			sessionDuration = Dash.identity,
		},
	},

	[EventNames.CommunitySidebarEntrypointExposure] = {
		context = "communitiesPage",
		eventType = "cmntyEntrypointExposure",
		additionalInfo = {
			entryPoint = "communitiesPage",
			pageRoute = "/sidebar",
		},
		formatRulesForAdditionalInfo = {
			groupId = Dash.identity,
			entrypointImpressionId = Dash.identity,
			sessionId = Dash.identity,
		},
	},

	[EventNames.CommunitySidebarEntrypointClick] = {
		context = "communitiesPage",
		eventType = "cmntyEntrypointClick",
		additionalInfo = {
			entryPoint = "communitiesPage",
			pageRoute = "/sidebar",
		},
		formatRulesForAdditionalInfo = {
			groupId = Dash.identity,
			entrypointImpressionId = Dash.identity,
			sessionId = Dash.identity,
		},
	},

	[EventNames.CommunitySidebarSectionClicked] = {
		context = "communitySidebar",
		eventType = "groupPageClickEvent",
		additionalInfo = {
			clickTargetType = "tab",
			locationTab = "sidebar",
			pageRoute = "/sidebar",
		},
		formatRulesForAdditionalInfo = {
			groupId = Dash.identity,
			clickTargetId = Dash.identity,
			sessionId = Dash.identity,
		},
	},

	[EventNames.CommunitySidebarCategoryClicked] = {
		context = "communitySidebar",
		eventType = "groupPageClickEvent",
		additionalInfo = {
			clickTargetType = "changeCategory",
			locationTab = "sidebar",
			pageRoute = "/sidebar",
		},
		formatRulesForAdditionalInfo = {
			groupId = Dash.identity,
			clickTargetId = Dash.identity,
			sessionId = Dash.identity,
		},
	},

	[EventNames.CommunitySidebarSectionToggled] = {
		context = "communitySidebar",
		eventType = "cmntySidebarSectionToggled",
		additionalInfo = {
			locationTab = "sidebar",
			pageRoute = "/sidebar",
		},
		formatRulesForAdditionalInfo = {
			groupId = Dash.identity,
			section = Dash.identity,
			expanded = Dash.identity,
			sessionId = Dash.identity,
		},
	},

	[EventNames.CommunitySidebarExploreClicked] = {
		context = "communitySidebar",
		eventType = "groupPageClickEvent",
		additionalInfo = {
			clickTargetType = "explore",
			groupId = 0,
			locationTab = "sidebar",
			pageRoute = "/sidebar",
		},
		formatRulesForAdditionalInfo = { sessionId = Dash.identity },
	},

	[EventNames.CommunitySidebarSearchClicked] = {
		context = "communitySidebar",
		eventType = "groupPageClickEvent",
		additionalInfo = {
			clickTargetType = "search",
			groupId = 0,
			locationTab = "sidebar",
			pageRoute = "/sidebar",
		},
		formatRulesForAdditionalInfo = { sessionId = Dash.identity },
	},

	[EventNames.CommunitySidebarCreateClicked] = {
		context = "communitySidebar",
		eventType = "groupPageClickEvent",
		additionalInfo = {
			clickTargetType = "createGroup",
			groupId = 0,
			locationTab = "sidebar",
			pageRoute = "/sidebar",
		},
		formatRulesForAdditionalInfo = { sessionId = Dash.identity },
	},

	[EventNames.GroupHeaderMembersClicked] =
		if FFlagEnableGroupMembersSduiPage then groupHomepageClick("membersList") else nil, -- inferred equivalent call
}