local CurrentExperienceInviteUpdated = require(script.CurrentExperienceInviteUpdated)
local CurrentExperienceInviteDismissed = require(script.CurrentExperienceInviteDismissed)
local CurrentExperienceInviteReceived = require(script.CurrentExperienceInviteReceived)
local CurrentExperienceInviteStatusUpdated = require(script.CurrentExperienceInviteStatusUpdated)
local CurrentSquadUpdated = require(script.CurrentSquadUpdated)
local SelfPermissionUpdated = require(script.SelfPermissionUpdated)

return {
	CurrentExperienceInviteUpdated = CurrentExperienceInviteUpdated,
	CurrentExperienceInviteDismissed = CurrentExperienceInviteDismissed,
	CurrentExperienceInviteReceived = CurrentExperienceInviteReceived,
	CurrentExperienceInviteStatusUpdated = CurrentExperienceInviteStatusUpdated,
	CurrentSquadUpdated = CurrentSquadUpdated,
	SelfPermissionUpdated = SelfPermissionUpdated,
}