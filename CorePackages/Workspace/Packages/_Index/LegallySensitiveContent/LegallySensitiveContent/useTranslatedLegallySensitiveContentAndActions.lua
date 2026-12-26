local LegallySensitiveContent = script:FindFirstAncestor("LegallySensitiveContent")
local parent = LegallySensitiveContent.Parent

local React = require(parent.React)

local userSettingsService = require(LegallySensitiveContent.Services.userSettingsService)
local updateUserSetting = userSettingsService.updateUserSetting
local usersConsentsService = require(LegallySensitiveContent.Services.usersConsentsService)
local grantOneTimeUserConsent = usersConsentsService.grantOneTimeUserConsent
local dependencies = require(LegallySensitiveContent.dependencies)
local useLocalization = dependencies.Localization.Hooks.useLocalization
local LegallySensitiveContentConstants = require(LegallySensitiveContent.Constants.LegallySensitiveContentConstants)
local AuditUtils = require(LegallySensitiveContent.Utils.AuditUtils)
local getEncodedAuditHeader = AuditUtils.getEncodedAuditHeader
local ConsentName = require(LegallySensitiveContent.Enums.ConsentName)
local LegallySensitiveContentTypes = require(LegallySensitiveContent.Types.LegallySensitiveContentTypes)

local function useTranslatedLegallySensitiveContentAndActions(key, p: string)
	local localization = useLocalization({
		phoneNumberDiscoverabilityUpsellNotNow = LegallySensitiveContentConstants.phoneNumberDiscoverabilityUpsell.notNow,
		phoneNumberDiscoverabilityUpsellTurnOn = LegallySensitiveContentConstants.phoneNumberDiscoverabilityUpsell.turnOn,
		phoneNumberDiscoverabilityUpsellTitle = LegallySensitiveContentConstants.phoneNumberDiscoverabilityUpsell.title,
		phoneNumberDiscoverabilityUpsellContent = LegallySensitiveContentConstants.phoneNumberDiscoverabilityUpsell.content,

		photoToAvatarTitle = LegallySensitiveContentConstants.photoToAvatar.title,
		photoToAvatarBodyText = LegallySensitiveContentConstants.photoToAvatar.bodyText,
		photoToAvatarPrivacyLinkText = LegallySensitiveContentConstants.photoToAvatar.privacyLinkText,
		photoToAvatarAgreeButton = LegallySensitiveContentConstants.photoToAvatar.agreeButton,
		photoToAvatarCancelButton = LegallySensitiveContentConstants.photoToAvatar.cancelButton,

		allowMarketingEmailCheckboxAccountUpgradeConsent = if key == ConsentName.allowMarketingEmailCheckboxAccountUpgrade and LegallySensitiveContentConstants.allowMarketingEmailCheckboxAccountUpgrade.consentSourceContentId ~= ""
			then LegallySensitiveContentConstants.allowMarketingEmailCheckboxAccountUpgrade.consent
			else nil,
	})

	local dict = {
		[ConsentName.phoneNumberDiscoverabilityUpsell] = {
			wordsOfConsent = {
				notNow = localization.phoneNumberDiscoverabilityUpsellNotNow,
				turnOn = localization.phoneNumberDiscoverabilityUpsellTurnOn,
				title = localization.phoneNumberDiscoverabilityUpsellTitle,
				content = localization.phoneNumberDiscoverabilityUpsellContent,
			},
		},
		[ConsentName.allowMarketingEmailCheckboxAccountUpgrade] = {
			wordsOfConsent = {
				consent = localization.allowMarketingEmailCheckboxAccountUpgradeConsent,
			},
		},
		[ConsentName.allowMarketingEmailAutoOptInAccountUpgrade] = { wordsOfConsent = {} },
	}

	local function updateSettingWithAuditing(key2: string, value, p2)
		local encodedAuditHeader = getEncodedAuditHeader(key, localization, p, p2)
		local success, result = pcall(function()
			updateUserSetting(key2, value, encodedAuditHeader)
		end)
		if not success then
			warn("Failed to update setting with auditing:", result)
		end
	end

	local function getBase64EncodedAuditHeader(p2)
		return getEncodedAuditHeader(key, localization, p, p2)
	end

	local function grantOneTimeUserConsentWithAuditing(p2: number?, userId)
		local encodedAuditHeader = getEncodedAuditHeader(key, localization, p, userId)
		local success, result = pcall(function()
			grantOneTimeUserConsent(key, p2, encodedAuditHeader)
		end)
		if not success then
			warn("Failed to grant one time user consent with auditing:", result)
		end
	end

	local entry = dict[key]
	local v = {
		getBase64EncodedAuditHeader = getBase64EncodedAuditHeader,
		updateSettingWithAuditing = updateSettingWithAuditing,
		grantOneTimeUserConsentWithAuditing = grantOneTimeUserConsentWithAuditing,
	}

	return entry, v
end

return useTranslatedLegallySensitiveContentAndActions