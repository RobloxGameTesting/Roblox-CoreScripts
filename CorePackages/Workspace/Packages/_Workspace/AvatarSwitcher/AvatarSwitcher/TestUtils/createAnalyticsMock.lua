local AvatarSwitcher = script:FindFirstAncestor("AvatarSwitcher")
local parent = AvatarSwitcher.Parent

local JestGlobals = require(parent.Dev.JestGlobals)
local jest = JestGlobals.jest

local function createAnalyticsMock()
	local addUnifiedEventLogging = jest.fn()

	local v = {
		addUnifiedEventLogging = addUnifiedEventLogging,
		sendAXCounterV2 = jest.fn(),
		useUnifiedEventListener = { useUnifiedEventListenerInExperience = jest.fn() },
		UnifiedEventLogEnums = {
			MarketplaceUnifiedAction = { UI_ELEMENT_CLICK = "UI_ELEMENT_CLICK" },
		},
	}

	return v, addUnifiedEventLogging
end

return createAnalyticsMock