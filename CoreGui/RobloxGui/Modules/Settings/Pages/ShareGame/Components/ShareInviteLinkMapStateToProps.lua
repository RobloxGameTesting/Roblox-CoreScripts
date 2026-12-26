local CorePackages = game:GetService("CorePackages")
local ReducerDependencies = require(CorePackages.Workspace.Packages.NotificationsCommon).ReducerDependencies

local ShareLinksNetworking = ReducerDependencies.ShareLinksNetworking
local ShareLinksRodux = ReducerDependencies.ShareLinksRodux

local function ShareInviteLinkMapStateToProps(props)
	return {
		shareInviteLink = props.ShareLinks.Invites.ShareInviteLink,

		fetchShareInviteLinkNetworkStatus = ShareLinksNetworking.GenerateLink.getStatus(props, {
			linkType = ShareLinksRodux.Enums.LinkType.ExperienceInvite.rawValue(),
		}),
	}
end

return ShareInviteLinkMapStateToProps