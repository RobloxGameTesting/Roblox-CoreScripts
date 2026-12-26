local Groups = script:FindFirstAncestor("Groups")
local constants = require(Groups.Common.constants)
local createGroupSidebarState = require(Groups.Stores.createGroupSidebarState)
local useGroupSidebarSection = require(Groups.Hooks.useGroupSidebarSection)

return table.freeze({
	Context = require(Groups.Contexts.GroupSidebarContext),

	actions = require(Groups.Navigation.groupSidebarActions),

	destinations = require(Groups.Navigation.groupDestinations),

	useAnalytics = require(Groups.Hooks.useGroupSidebarAnalytics),

	useSection = useGroupSidebarSection,
	listSize = constants.SIDEBAR_LIST_SIZE,

	foldSearchText = require(Groups.Common.foldSearchText),

	getEntryIdentifier = require(Groups.Common.getSidebarEntryIdentifier),

	isValidGroupId = require(Groups.Common.getGroupSduiPageConfig).isValidGroupId,
})