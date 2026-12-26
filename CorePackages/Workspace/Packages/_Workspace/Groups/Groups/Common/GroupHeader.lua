local Groups = script:FindFirstAncestor("Groups")
local GroupPageFrameContext = require(Groups.Contexts.GroupPageFrameContext)
local GroupsRoutes = require(Groups.Navigation.GroupsRoutes)
local constants = require(Groups.Common.constants)

return table.freeze({
	FrameContext = GroupPageFrameContext,
	aboutStore = require(Groups.Stores.createGroupAboutStore)(),

	EventNames = require(Groups.Analytics.EventNames),

	contentMaxWidth = constants.COMMUNITY_CONTENT_MAX_WIDTH,

	getEntryIdentifier = require(Groups.Common.getHeaderEntryIdentifier),

	verificationModalRoute = GroupsRoutes.CommunityVerificationModal,
})