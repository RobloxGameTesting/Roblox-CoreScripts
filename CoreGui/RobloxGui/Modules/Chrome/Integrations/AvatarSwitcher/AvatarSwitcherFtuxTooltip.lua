local Chrome = script:FindFirstAncestor("Chrome")

local CorePackages = game:GetService("CorePackages")

local Service = require(Chrome.Service)
local Constants = require(Chrome.ChromeShared.Unibar.Constants)
local useMappedSignal = require(CorePackages.Workspace.Packages.Chrome).Hooks.useMappedSignal
local CommonFtuxTooltip = require(Chrome.Integrations.CommonFtuxTooltip)
local priority = game:DefineFastInt("AvatarSwitcherTooltipPriority", 3000)

local localStorageKey = game:DefineFastString("AvatarSwitcherTooltipStorageKey", "AvatarSwitcherTooltipStorageKey")
local showDelay = game:DefineFastInt("AvatarSwitcherTooltipShowDelay", 1000)
local dismissDelay = game:DefineFastInt("AvatarSwitcherTooltipDismissDelay", 8500)

local function AvatarSwitcherFtuxTooltip(p)
	local integrations = Service:integrations()
	local integration = integrations[Constants.AVATAR_SWITCHER_ID]
	local availability = if integration then integration.availability else nil
	local mappedSignal = useMappedSignal(availability)
	local isAvailable = mappedSignal == Service.AvailabilitySignal.Available

	return isAvailable and CommonFtuxTooltip({
		id = "AVATAR_SWITCHER_TOOLTIP",
		priority = priority,
		isIconVisible = p.visible,
		headerKey = "CoreScripts.FTUX.Heading.NewAvatarSwitcher",
		bodyKey = "CoreScripts.FTUX.Label.AvatarSwitcherDescription",
		localStorageKey = localStorageKey,
		showDelay = showDelay,
		dismissDelay = dismissDelay,
	})
end

return AvatarSwitcherFtuxTooltip