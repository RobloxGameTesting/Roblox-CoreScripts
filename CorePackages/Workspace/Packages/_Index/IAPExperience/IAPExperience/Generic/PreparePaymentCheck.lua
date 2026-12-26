local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local UserInputService = game:GetService("UserInputService")
local PaymentPlatform = require(parent2.Enums.PaymentPlatform)
local Url = require(parent3.Http).Url
local HttpRbxApiService = game:GetService("HttpRbxApiService")
local HttpService = game:GetService("HttpService")
local IsVRAppBuild = require(parent3.AppCommonLib).IsVRAppBuild
local isTenFootInterface = require(parent3.AppCommonLib).isTenFootInterface
local getBlockingConsolePreparePaymentCheck = require(parent2.Flags.getBlockingConsolePreparePaymentCheck)
local getIsQuestPlatform = require(parent2.Utility.getIsQuestPlatform)
local default = require(parent3.LoggingProtocol).default
local PreparePaymentCheckCounter = require(parent.Events.PreparePaymentCheckCounter)

local defineFastFlag = game:DefineFastFlag("UsePlaystationPaymentsProtocolCommonFunctions", false)

function GetPaymentMethod(platform): string
	if platform == Enum.Platform.PS4 then
		return "PlaystationStore"
	elseif platform == PaymentPlatform.Maquettes or getIsQuestPlatform() then
		return "QuestStore"
	elseif platform == Enum.Platform.XBoxOne then
		return "XboxStore"
	end
	return ""
end

function IsPreparePaymentSuccessful(paymentMethod: string, providerProductId: string): boolean
	local json = HttpService:JSONEncode({
		paymentMethod = paymentMethod,
		providerProductId = providerProductId,
	})

	local success, result = pcall(function()
		return HttpRbxApiService:PostAsyncFullUrl(Url.APIS_URL .. "payments-gateway/v1/prepare-payment", json)
	end)

	if not success then
		default:logRobloxTelemetryCounter(PreparePaymentCheckCounter, 1, {
			paymentMethod = paymentMethod,
			result = "Error",
		})
		return true
	elseif HttpService:JSONDecode(result).isSuccess then
		default:logRobloxTelemetryCounter(PreparePaymentCheckCounter, 1, {
			paymentMethod = paymentMethod,
			result = "Success",
		})
		return true
	end
	default:logRobloxTelemetryCounter(PreparePaymentCheckCounter, 1, {
		paymentMethod = paymentMethod,
		result = "Failed",
	})
	return false
end

function ConsolePreparePaymentCheck(providerProductId: string)
	local platform = UserInputService:GetPlatform()
	local paymentMethod = GetPaymentMethod(platform)

	if defineFastFlag and (platform == Enum.Platform.PS4 or platform == Enum.Platform.PS5) then
		return true
	end

	if paymentMethod == "" or platform == Enum.Platform.XBoxOne then
		return true
	end

	return IsPreparePaymentSuccessful(paymentMethod, providerProductId)
end

return function(providerProductId: string)
	if IsVRAppBuild() or isTenFootInterface() then
		local result = ConsolePreparePaymentCheck(providerProductId)
		if not getBlockingConsolePreparePaymentCheck() then
			result = true
		end
		return result
	end
	return true
end