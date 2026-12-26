local AbuseReportMenu = script:FindFirstAncestor("AbuseReportMenu")
local CorePackages = game:GetService("CorePackages")
local Cryo = require(CorePackages.Packages.Cryo)
local VerifiedBadges = require(CorePackages.Workspace.Packages.VerifiedBadges)
local UserLib = require(CorePackages.Workspace.Packages.UserLib)
local Types = require(AbuseReportMenu.Components.Types)
local Constants = require(AbuseReportMenu.Components.Constants)

local InExperienceCapabilities = require(CorePackages.Workspace.Packages.InExperienceCapabilities).InExperienceCapabilities

local PlayerModalSelectorMenuConfig = {}
PlayerModalSelectorMenuConfig.componentType = "modalSelector"

function PlayerModalSelectorMenuConfig.getIsVisible(_): boolean
	return true
end
function PlayerModalSelectorMenuConfig.getMenuItems(p)
	local mapped = Cryo.List.map(p.playerObjects, function(playerObject)
		local verified
		if UserLib.Utils.isPlayerVerified(playerObject) then
			verified = VerifiedBadges.emoji.verified
		else
			verified = ""
		end

		return {
			label = playerObject.DisplayName .. verified,
			subLabel =
				if InExperienceCapabilities.canDisplayPeoplesUsernames then "[@" .. playerObject.Name .. "]" else nil,

			identifier = playerObject.Name,
		}
	end)
	return mapped
end
function PlayerModalSelectorMenuConfig.getSelectedValue(p)
	local allegedAbuser = p.allegedAbuser
	if allegedAbuser then
		local displayName = allegedAbuser.DisplayName
		local name = allegedAbuser.Name

		return displayName .. (if InExperienceCapabilities.canDisplayPeoplesUsernames then "[@" .. name .. "]" else "")
	end

	return nil
end
function PlayerModalSelectorMenuConfig.onUpdateSelectedOption(p, p2, callback, p3)
	if p.identifier then
		local identifier = p.identifier
		for _, abuser in p2.playerObjects do
			if identifier == abuser.Name then
				local userId = abuser.UserId
				p3.analyticsDispatch({ type = Constants.AnalyticsActions.IncrementPersonChanged })
				callback({
					type = Constants.PlayerMenuActions.UpdateAbuser,
					abuseId = userId,
					abuser = abuser,
				})
			end
		end
	end
end

PlayerModalSelectorMenuConfig.fieldLabel = "WhichPerson"
PlayerModalSelectorMenuConfig.componentName = "PlayerSelector"
return PlayerModalSelectorMenuConfig