local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local default = require(parent.ExternalContentSharingProtocol).ExternalContentSharingProtocol.default
local UniversalShareSheet = require(parent.ShareSheet).UniversalShareSheet
local SharedFlags = require(parent.SharedFlags)

local createExperienceShareLink = require(BuildExperience.utils.createExperienceShareLink)

local FFlagEnableShareSheet = SharedFlags.FFlagEnableShareSheet
local isSubjectToDesktopPolicies = SharedFlags.isSubjectToDesktopPolicies

local function sharePrivateExperience(p: number)
	return createExperienceShareLink(p):andThen(function(p: string?)
		if p == nil then
			error("sharePrivateExperience: no share link returned")
		end

		if FFlagEnableShareSheet then
			UniversalShareSheet.show({
				url = p,
				context = "BuildExperiencePrivateInvitesShareLink",
				recipientSource = UniversalShareSheet.RecipientSource.OneToOneFriends,
			})

			return nil
		elseif isSubjectToDesktopPolicies() then
			default:setClipboardText({
				text = p,
				context = "BuildExperiencePrivateInvitesShareLink",
			})

			return {
				url = p,
				copiedToClipboard = true,
			}
		end
		default:shareUrl({
			url = p,
			context = "BuildExperiencePrivateInvitesShareLink",
		})

		return {
			url = p,
			copiedToClipboard = false,
		}
	end)
end

return sharePrivateExperience