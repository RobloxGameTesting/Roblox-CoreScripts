local Package = script.Parent.Parent
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local isTenFootInterface = require(Package.Parent.AppCommonLib).isTenFootInterface
local GetFFlagDisableRobuxUpsell = require(Package.Flags.GetFFlagDisableRobuxUpsell)

local ExternalSettings = {}

function ExternalSettings.new()
	local self = {}

	setmetatable(self, {
		__tostring = function(): string
			return "Service(ExternalSettings)"
		end,
	})

	function self.getPlatform()
		return UserInputService:GetPlatform()
	end

	function self.isStudio(): boolean
		return RunService:IsStudio()
	end

	function self.isThirdPartyPurchaseAllowed()
		local isThirdPartyPurchaseAllowed = true
		pcall(function()
			isThirdPartyPurchaseAllowed = game:GetService("PermissionsService"):GetIsThirdPartyPurchaseAllowed()
		end)
		return isThirdPartyPurchaseAllowed
	end

	function self.getLuaUseThirdPartyPermissions(): boolean
		return true
	end

	function self.getFlagBypassThirdPartySettingForRobloxPurchase(): boolean
		return true
	end

	function self.getFlagRestrictSales2()
		return settings():GetFFlag("RestrictSales2")
	end

	function self.getFlagOrder66()
		return settings():GetFFlag("Order66")
	end

	function self.isTenFootInterface()
		return isTenFootInterface()
	end

	function self.getFFlagDisableRobuxUpsell()
		return GetFFlagDisableRobuxUpsell()
	end

	return self
end

return ExternalSettings