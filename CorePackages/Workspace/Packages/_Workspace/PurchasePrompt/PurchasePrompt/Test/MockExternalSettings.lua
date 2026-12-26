local parent = script.Parent.Parent

local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local purchasePromptParent = PurchasePrompt.Parent
local PurchasePromptDeps = require(purchasePromptParent.PurchasePromptDeps)
local Cryo = PurchasePromptDeps.Cryo

local v = {
	RestrictSales2 = false,
	Order66 = false,
}

local MockExternalSettings = {}

function MockExternalSettings.new(p, p2, options, p3)
	local functions = {}

	options = Cryo.Dictionary.join(v, options or {})

	local function getMockFlag(luaUseThirdPartyPermissions, p) -- 1 equivalent call inferred from this helper
		if luaUseThirdPartyPermissions ~= nil then
			return luaUseThirdPartyPermissions
		end
		return p
	end

	function functions.getPlatform()
		return p3 or Enum.Platform.Windows
	end

	function functions.isStudio()
		return p or false
	end

	function functions.isThirdPartyPurchaseAllowed()
		return options.PermissionsServiceIsThirdPartyPurchaseAllowed
	end

	function functions.getLuaUseThirdPartyPermissions()
		return getMockFlag(options.LuaUseThirdPartyPermissions, true) -- inferred equivalent call
	end

	function functions.getFlagBypassThirdPartySettingForRobloxPurchase()
		return options.BypassThirdPartySettingForRobloxPurchase
	end

	function functions.getFlagRestrictSales2()
		return options.RestrictSales2
	end

	function functions.getFlagOrder66()
		return options.Order66
	end

	function functions.isTenFootInterface()
		return p2
	end

	function functions.getFFlagDisableRobuxUpsell()
		return options.DisableRobuxUpsell
	end

	return functions
end

return MockExternalSettings