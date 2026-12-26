local Package = script.Parent.Parent

local PaymentPlatform = require(Package.Enums.PaymentPlatform)
local FFlagEnablePioneerPaymentsPlatform = require(Package.Flags.FFlagEnablePioneerPaymentsPlatform)
local getIsPioneerBuild = require(Package.Utils.getIsPioneerBuild)

return function(platform, flag, flag2)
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
		return PaymentPlatform.Web
	elseif platform == Enum.Platform.Android then
		if flag then
			return PaymentPlatform.Midas
		elseif flag2 then
			return PaymentPlatform.Amazon
		end
		return PaymentPlatform.Google
	elseif platform == Enum.Platform.UWP then
		return PaymentPlatform.UWP
	end
	return PaymentPlatform.None
end