local script2 = script

local EventNames = require(script2.Analytics.EventNames)
local Types = require(script2.Common.Types)
local getGroupSduiPageConfig = require(script2.Common.getGroupSduiPageConfig)

return {
	GroupsInExperienceApp = require(script2.GroupsInExperienceApp),

	GroupsList = require(script2.Components.GroupsList),
	GroupsPage = require(script2.Components.GroupsPage),

	Common = require(script2.Common),

	Networking = require(script2.Networking),

	Contexts = require(script2.Contexts),

	Hooks = require(script2.Hooks),

	Navigation = require(script2.Navigation),

	CommunityListRouting = require(script2.CommunityListRouting),

	getCommunityLinkRouting = function()
		return require(script2.CommunityLinkRouting)
	end,

	getGroupSidebar = function()
		return require(script2.Common.GroupSidebar)
	end,

	getGroupHeader = function()
		return require(script2.Common.GroupHeader)
	end,

	getGroupMembers = function()
		return require(script2.Common.GroupMembers)
	end,

	["jest.config"] = script["jest.config"],
}