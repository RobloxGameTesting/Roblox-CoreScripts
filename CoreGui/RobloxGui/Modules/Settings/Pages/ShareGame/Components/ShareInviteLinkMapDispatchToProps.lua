local CorePackages = game:GetService("CorePackages")
local ReducerDependencies = require(CorePackages.Workspace.Packages.NotificationsCommon).ReducerDependencies

local ShareLinksNetworking = ReducerDependencies.ShareLinksNetworking
local ShareLinksRodux = ReducerDependencies.ShareLinksRodux

local function ShareInviteLinkMapDispatchToProps(callback)
	return {
		fetchShareInviteLink = function()
			callback(ShareLinksNetworking.GenerateLink.API({
				linkType = ShareLinksRodux.Enums.LinkType.ExperienceInvite.rawValue(),
			}))
		end,
	}
end

return ShareInviteLinkMapDispatchToProps