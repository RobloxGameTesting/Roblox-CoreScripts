local HttpService = game:GetService("HttpService")
local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent
local React = require(parent.React)
local GroupSidebarContext = require(Groups.Contexts.GroupSidebarContext)
local EventNames = require(Groups.Analytics.EventNames)
local useGroupsAnalytics = require(Groups.Hooks.useGroupsAnalytics)
local createGroupSidebarState = require(Groups.Stores.createGroupSidebarState)

local function createSidebarAnalytics(groupSidebar, fireAnalyticsEvent)
	local function entrypoint(groupId: string, entrypointImpressionId: string) -- 2 equivalent calls inferred from this helper
		return {
			groupId = tonumber(groupId),
			entrypointImpressionId = entrypointImpressionId,
			sessionId = groupSidebar.sessionId(),
		}
	end
	local function click(clicked, groupId: string, clickTargetId: string) -- 2 equivalent calls inferred from this helper
		fireAnalyticsEvent(clicked, {
			groupId = tonumber(groupId),
			clickTargetId = clickTargetId,
			sessionId = groupSidebar.sessionId(),
		})
	end
	return {
		pageShown = function()
			if groupSidebar.exposePage() then
				fireAnalyticsEvent(EventNames.CommunitySidebarPageExposure, { sessionId = groupSidebar.sessionId() })
			end
		end,

		sessionStarted = function()
			local result = groupSidebar.startSession()
			if result then
				fireAnalyticsEvent(EventNames.CommunitySidebarSessionStart, result)
			end
		end,
		sessionEnded = function()
			local result = groupSidebar.endSession()
			if result then
				fireAnalyticsEvent(EventNames.CommunitySidebarSessionEnd, result)
			end
		end,

		exploreClicked = function()
			fireAnalyticsEvent(EventNames.CommunitySidebarExploreClicked, { sessionId = groupSidebar.sessionId() })
		end,

		searchClicked = function()
			fireAnalyticsEvent(EventNames.CommunitySidebarSearchClicked, { sessionId = groupSidebar.sessionId() })
		end,

		createClicked = function()
			fireAnalyticsEvent(EventNames.CommunitySidebarCreateClicked, { sessionId = groupSidebar.sessionId() })
		end,

		communityShown = function(groupId: string, entrypointImpressionId: string)
			fireAnalyticsEvent(
				EventNames.CommunitySidebarEntrypointExposure,
				entrypoint(groupId, entrypointImpressionId) -- inferred equivalent call
			)
		end,

		communityClicked = function(groupId: string)
			local entrypointImpressionId = groupSidebar.rowImpressionId(groupId) or HttpService:GenerateGUID(false)
			fireAnalyticsEvent(EventNames.CommunitySidebarEntrypointClick, entrypoint(groupId, entrypointImpressionId)) -- inferred equivalent call
		end,

		sectionClicked = function(groupId: string, clickTargetId: string)
			click(EventNames.CommunitySidebarSectionClicked, groupId, clickTargetId) -- inferred equivalent call
		end,
		categoryClicked = function(groupId: string, clickTargetId: string)
			click(EventNames.CommunitySidebarCategoryClicked, groupId, clickTargetId) -- inferred equivalent call
		end,
		sectionToggled = function(groupId: string, section: string, flag: boolean)
			fireAnalyticsEvent(EventNames.CommunitySidebarSectionToggled, {
				groupId = tonumber(groupId),
				section = section,
				expanded = if flag then 1 else 0,
				sessionId = groupSidebar.sessionId(),
			})
		end,
	}
end

local function useGroupSidebarAnalytics()
	local groupSidebar = React.useContext(GroupSidebarContext)
	assert(groupSidebar, "Community sidebar analytics requires its page provider")
	local fireAnalyticsEvent = useGroupsAnalytics().fireAnalyticsEvent

	return React.useMemo(function()
		return createSidebarAnalytics(groupSidebar, fireAnalyticsEvent)
	end, { groupSidebar, fireAnalyticsEvent })
end

return useGroupSidebarAnalytics