local parent = script.Parent.Parent
local PaymentPlatform = require(parent.Enums.PaymentPlatform)

return function(p): string
	if p == PaymentPlatform.Web then
		return "Web"
	elseif p == PaymentPlatform.Apple then
		return "AppleAppStore"
	elseif p == PaymentPlatform.Google then
		return "GooglePlayStore"
	elseif p == PaymentPlatform.Amazon then
		return "AmazonStore"
	elseif p == PaymentPlatform.UWP then
		return "WindowsStore"
	elseif p == PaymentPlatform.Xbox then
		return "XboxStore"
	elseif p == PaymentPlatform.Maquettes then
		return "MaquettesStore"
	elseif p == PaymentPlatform.Palisades then
		return "PalisadesStore"
	elseif p == PaymentPlatform.Microsoft then
		return "MicrosoftStore"
	elseif p == PaymentPlatform.MilkyWay then
		return "MilkyWayStore"
	elseif p == PaymentPlatform.Pioneer then
		return "PioneerStore"
	end
	return "None"
end