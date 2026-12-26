local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local PaymentPlatform = require(PurchasePrompt.Enums.PaymentPlatform)
local GetFFlagEnablePalisadesPaymentsPlatform = require(PurchasePrompt.Flags.GetFFlagEnablePalisadesPaymentsPlatform)
local FFlagEnablePioneerPaymentsPlatform = require(PurchasePrompt.Flags.FFlagEnablePioneerPaymentsPlatform)
local getIsPioneerBuild = require(PurchasePrompt.Utils.getIsPioneerBuild)

local FFlagEnableMicrosoftStorePaymentsPlatform = require(parent.SharedFlags).FFlagEnableMicrosoftStorePaymentsPlatform
local FFlagEnableMilkyWayPaymentsPlatformV2 = require(parent.SharedFlags).FFlagEnableMilkyWayPaymentsPlatformV2

local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local getAppFeaturePolicies = UniversalAppPolicy.getAppFeaturePolicies

return function(platform, flag, flag2, flag3)
	if platform == Enum.Platform.XBoxOne then
		return PaymentPlatform.Xbox
	elseif platform == Enum.Platform.IOS then
		if flag then
			return PaymentPlatform.Midas
		end
		return PaymentPlatform.Apple
	elseif platform == Enum.Platform.Windows or platform == Enum.Platform.OSX or platform == Enum.Platform.Linux then
		if FFlagEnablePioneerPaymentsPlatform and getIsPioneerBuild() then
			return PaymentPlatform.Pioneer
		end

		if
			FFlagEnableMicrosoftStorePaymentsPlatform
			and getAppFeaturePolicies().getUsePaymentPlatformMicrosoftStore()
		then
			return PaymentPlatform.Microsoft
		end
		return PaymentPlatform.Web
	elseif platform == Enum.Platform.Android then
		if flag then
			return PaymentPlatform.Midas
		elseif flag2 then
			return PaymentPlatform.Amazon
		elseif flag3 then
			return PaymentPlatform.Maquettes
		end
		if FFlagEnableMilkyWayPaymentsPlatformV2 and getAppFeaturePolicies().getUsePaymentPlatformMilkyWayStore() then
			return PaymentPlatform.MilkyWay
		end
		return PaymentPlatform.Google
	elseif platform == Enum.Platform.UWP then
		return PaymentPlatform.UWP
	end
	if
		GetFFlagEnablePalisadesPaymentsPlatform()
		and (platform == Enum.Platform.PS4 or platform == Enum.Platform.PS5)
	then
		return PaymentPlatform.Palisades
	end
	return PaymentPlatform.None
end