local PhoneUpsell = script:FindFirstAncestor("PhoneUpsell")
local parent = PhoneUpsell.Parent

local React = require(parent.React)

local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking

local LuauPolyfill = require(parent.LuauPolyfill)

local PostUserOptIn = require(parent.VoiceChat).PostUserOptIn

local PhoneVerificationUpsellOverlay = require(PhoneUpsell.Components.PhoneVerificationUpsellOverlay)
local UpsellContainer = require(PhoneUpsell.Components.UpsellContainer)
local PhoneVerificationStatusOverlay = require(PhoneUpsell.Components.PhoneVerificationStatusOverlay)

local Cryo = require(parent.Cryo)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local mergeProps = require(PhoneUpsell.Utils.mergeProps)
local UIBlox = require(parent.UIBlox)
local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local Logging = require(parent.AppCommonLib).Logging

local FFlagFixUpsellVerificationToNavigateToOverlays = require(PhoneUpsell.Flags.FFlagFixUpsellVerificationToNavigateToOverlays)
local GetFFlagDisablePVUpsellDataConsent = require(parent.SharedFlags).GetFFlagDisablePVUpsellDataConsent
local FFlagHomePhoneVerificationUpsellNewCopy = require(parent.SharedFlags).FFlagHomePhoneVerificationUpsellNewCopy

local v = {
	onSuccess = function() end,
	closeUpsell = function() end,
	addPhoneTitleKey = "Feature.VerificationUpsell.Action.AddPhoneVoice",
	addPhoneDescriptionKey = "Feature.VerificationUpsell.Description.AddPhoneBodyVoice",
}

local function VoicePhoneVerificationUpsellOverlayWrapper(props)
	local mergedProps = mergeProps(v, props)
	local roactService = useRoactService(RoactNetworking)

	local state, setState = React.useState(false)
	local state2, setState2 = React.useState(false)

	local requireAddPhoneLegalTextCheckbox = useAppPolicy(function(p)
		return p.RequireExplicitVoiceConsent()
	end)

	local image = React.createElement(ImageSetLabel, {
		Size = UDim2.fromOffset(40, 40),
		Image = Images["icons/status/success_large"],
		BackgroundTransparency = 1,
	})

	local function onSuccess()
		PostUserOptIn(roactService, true, false)
			:andThen(function(p)
				if p then
					setState(true)
					task.delay(3, function()
						if FFlagFixUpsellVerificationToNavigateToOverlays then
							mergedProps.closeUpsell()
							mergedProps.onSuccess()
						else
							mergedProps.onSuccess()
							mergedProps.closeUpsell()
						end
					end)
				else
					setState2(true)
					task.delay(5, function()
						if FFlagFixUpsellVerificationToNavigateToOverlays then
							mergedProps.closeUpsell()
							mergedProps.onSuccess()
						else
							mergedProps.onSuccess()
							mergedProps.closeUpsell()
						end
					end)
					Logging.warn("Error getting UserOptIn. " .. tostring(p))
				end
			end)
			:catch(function()
				setState2(true)
				task.delay(5, function()
					if FFlagFixUpsellVerificationToNavigateToOverlays then
						mergedProps.closeUpsell()
						mergedProps.onSuccess()
					else
						mergedProps.onSuccess()
						mergedProps.closeUpsell()
					end
				end)
				Logging.warn("Exception posting PostUserOptIn")
			end)
	end

	local localization = useLocalization({
		verifySuccessKey = "Feature.VerificationUpsell.Heading.VoiceChatEnabledMobile",
		voiceErrorKey = "Feature.VerificationUpsell.Heading.VoiceChatError",
	})

	return React.createElement(React.Fragment, nil, {
		PhoneVerificationUpsellOverlay = React.createElement(
			UpsellContainer,
			Cryo.Dictionary.join(mergedProps, {
				onSuccess = onSuccess,
				addPhoneTitleKey = mergedProps.addPhoneTitleKey,
				addPhoneDescriptionKey = mergedProps.addPhoneDescriptionKey,
				addPhoneButtonKey = FFlagHomePhoneVerificationUpsellNewCopy and "Feature.AccountSettings.Action.Verify"
					or "Feature.VerificationUpsell.Action.EnableVoice",

				addPhoneLegalTextKey = requireAddPhoneLegalTextCheckbox
					and "Feature.VerificationUpsell.Description.VoiceLegalConsent"
					or FFlagHomePhoneVerificationUpsellNewCopy
						and "Feature.VerificationUpsell.Description.VoiceLegalDisclaimer3"
					or "Feature.VerificationUpsell.Description.VoiceLegalDisclaimer",
				alwaysShowAddPhoneLegalText = true,

				requireAddPhoneLegalTextCheckbox = requireAddPhoneLegalTextCheckbox,
				disableLegalText = GetFFlagDisablePVUpsellDataConsent(),
				shouldShowVerificationText = if FFlagHomePhoneVerificationUpsellNewCopy then true else nil,
			})
		),
		SuccessOverlay = state
			and React.createElement(PhoneVerificationStatusOverlay, {
				image = image,
				text = localization.verifySuccessKey,
			}),
		ErrorOverlay = state2
			and React.createElement(PhoneVerificationStatusOverlay, {
				image = image,
				text = localization.voiceErrorKey,
			}),
	})
end

return VoicePhoneVerificationUpsellOverlayWrapper