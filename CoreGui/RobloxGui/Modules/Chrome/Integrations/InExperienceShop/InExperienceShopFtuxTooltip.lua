local Chrome = script:FindFirstAncestor("Chrome")

local CorePackages = game:GetService("CorePackages")

local Service = require(Chrome.Service)
local Constants = require(Chrome.ChromeShared.Unibar.Constants)
local useMappedSignal = require(CorePackages.Workspace.Packages.Chrome).Hooks.useMappedSignal
local CommonFtuxTooltip = require(Chrome.Integrations.CommonFtuxTooltip)

local priority = game:DefineFastInt("InExperienceShopTooltipPriority", 3500)

local localStorageKey = game:DefineFastString("InExperienceShopTooltipStorageKey", "InExperienceShopTooltipStorageKey")
local showDelay = game:DefineFastInt("InExperienceShopTooltipShowDelay", 1000)
local dismissDelay = game:DefineFastInt("InExperienceShopTooltipDismissDelay", 7000)

local function InExperienceShopFtuxTooltip(p)
	local integrations = Service:integrations()
	local integration = integrations[Constants.IN_EXPERIENCE_SHOP_ID]
	local availability = if integration then integration.availability else nil
	local mappedSignal = useMappedSignal(availability)
	local isAvailable = mappedSignal == Service.AvailabilitySignal.Available

	return isAvailable and CommonFtuxTooltip({
		id = "IN_EXPERIENCE_SHOP_TOOLTIP",
		priority = priority,
		isIconVisible = p.visible,
		headerKey = "CoreScripts.FTUX.Heading.InExperienceShop",
		bodyKey = "CoreScripts.FTUX.Label.InExperienceShopDescription",
		localStorageKey = localStorageKey,
		showDelay = showDelay,
		dismissDelay = dismissDelay,
	})
end

return InExperienceShopFtuxTooltip