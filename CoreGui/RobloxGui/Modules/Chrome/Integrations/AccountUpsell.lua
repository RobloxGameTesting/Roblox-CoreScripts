local Chrome = script:FindFirstAncestor("Chrome")

local CorePackages = game:GetService("CorePackages")

local AccountUpgrade = require(CorePackages.Workspace.Packages.AccountUpgrade)
local Chrome2 = require(CorePackages.Workspace.Packages.Chrome)
local Service = require(Chrome.Service)
local InExperienceSideSheet = require(CorePackages.Workspace.Packages.InExperienceSideSheet)
local isPioneerLaunch = require(CorePackages.Workspace.Packages.PioneerUtils).isPioneerLaunch
local React = require(CorePackages.Packages.React)

local Pioneer = AccountUpgrade.AccountUpgradeFlow.Pioneer
local v

local function openAccountUpsell()
	local result = AccountUpgrade.InExperienceController.mount({
		flow = Pioneer,
		onComplete = function(p)
			if p.reason == "success" and v then
				v.availability:unavailable()
			end
		end,
	})
	if result == "already_mounted" then
		AccountUpgrade.InExperienceController.unmount()
	end
end

local function AccountUpsellIntegration(props)
	return React.createElement(InExperienceSideSheet.AccountUpsell, {
		layoutOrder = props.layoutOrder,
		placement = props.placement,
		onActivated = openAccountUpsell,
	})
end

local v2 = if isPioneerLaunch()
	then {
		id = "AccountUpsell",
		label = "CoreScripts.InGameMenu.UnlockMore.Title",
		activated = function() end,
		sideSheetPlacement = Chrome2.Enums.SideSheetPlacement.ScrollableContentBottom,
		components = { Widget = AccountUpsellIntegration },
	}
	else nil

if v2 then
	v2.initialAvailability = Service.AvailabilitySignal.Unavailable
	local result = Service:register(v2)
	v = result

	task.spawn(function()
		local availability = AccountUpgrade.Eligibility.getAvailability(Pioneer)
		if availability.granted then
			result.availability:available()
		end
	end)
end

return v or {}