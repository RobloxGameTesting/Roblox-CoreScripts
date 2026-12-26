local Package = script.Parent.Parent
local CryptoUtils = require(script.Parent.CryptoUtils)
local LegallySensitiveContentConstants = require(Package.Constants.LegallySensitiveContentConstants)
local dependencies = require(Package.dependencies)
local Base64 = dependencies.Base64
local ConsentName = require(Package.Enums.ConsentName)

local LegallySensitiveContentTypes = require(Package.Types.LegallySensitiveContentTypes)

local function getAuditDataForConsent(key, data)
	local dict = {
		[ConsentName.phoneNumberDiscoverabilityUpsell] = {
			{
				consentStringTemplate = data.phoneNumberDiscoverabilityUpsellNotNow,
				sourceContentId = LegallySensitiveContentConstants.phoneNumberDiscoverabilityUpsell.notNowSourceContentId,
			},
			{
				consentStringTemplate = data.phoneNumberDiscoverabilityUpsellTurnOn,
				sourceContentId = LegallySensitiveContentConstants.phoneNumberDiscoverabilityUpsell.turnOnSourceContentId,
			},
			{
				consentStringTemplate = data.phoneNumberDiscoverabilityUpsellTitle,
				sourceContentId = LegallySensitiveContentConstants.phoneNumberDiscoverabilityUpsell.titleSourceContentId,
			},
			{
				consentStringTemplate = data.phoneNumberDiscoverabilityUpsellContent,
				sourceContentId = LegallySensitiveContentConstants.phoneNumberDiscoverabilityUpsell.contentSourceContentId,
			},
		},

		[ConsentName.PhotoToAvatar] = {
			{
				consentStringTemplate = data.photoToAvatarTitle,
				sourceContentId = LegallySensitiveContentConstants.photoToAvatar.titleSourceContentId,
			},
			{
				consentStringTemplate = data.photoToAvatarBodyText,
				sourceContentId = LegallySensitiveContentConstants.photoToAvatar.bodyTextSourceContentId,
			},
			{
				consentStringTemplate = data.photoToAvatarPrivacyLinkText,
				sourceContentId = LegallySensitiveContentConstants.photoToAvatar.privacyLinkTextSourceContentId,
			},
			{
				consentStringTemplate = data.photoToAvatarAgreeButton,
				sourceContentId = LegallySensitiveContentConstants.photoToAvatar.agreeButtonSourceContentId,
			},
			{
				consentStringTemplate = data.photoToAvatarCancelButton,
				sourceContentId = LegallySensitiveContentConstants.photoToAvatar.cancelButtonSourceContentId,
			},
		},

		[ConsentName.allowMarketingEmailCheckboxAccountUpgrade] = {
			{
				consentStringTemplate = data.allowMarketingEmailCheckboxAccountUpgradeConsent,
				sourceContentId = LegallySensitiveContentConstants.allowMarketingEmailCheckboxAccountUpgrade.consentSourceContentId,
			},
		},

		[ConsentName.allowMarketingEmailAutoOptInAccountUpgrade] = {},
	}

	local entry = dict[key]
	if entry then
		return entry
	end
	return {}
end

local function getAuditHeaderValue(auditData, surface: string, items): string
	local varsBySourceContentId = {}

	for _, item in ipairs(auditData) do
		local vars = {
			hash = CryptoUtils.hashStringWithFnv1a32(item.consentStringTemplate),
		}

		if item.vars ~= nil then
			for k, var in pairs(item.vars) do
				vars[k] = var
			end
		end

		varsBySourceContentId[item.sourceContentId] = vars
	end

	local value = {
		surface = surface,
		content = if next(varsBySourceContentId) ~= nil then varsBySourceContentId else nil,
	}
	if items then
		for k, item in pairs(items) do
			value[k] = item
		end
	end
	return game:GetService("HttpService"):JSONEncode(value)
end

local function getEncodedAuditHeader(p, data, surface: string, items)
	local auditData = getAuditDataForConsent(p, data)
	local auditHeaderValue = getAuditHeaderValue(auditData, surface, items)
	local url = Base64.EncodeUrl(auditHeaderValue)
	return url
end

return {
	getAuditDataForConsent = getAuditDataForConsent,
	getAuditHeaderValue = getAuditHeaderValue,
	getEncodedAuditHeader = getEncodedAuditHeader,
}