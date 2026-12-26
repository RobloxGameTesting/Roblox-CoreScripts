local SocialUpsell = script:FindFirstAncestor("SocialUpsell")
local parent = SocialUpsell.Parent

local AmpUpsell = require(parent.AmpUpsell)
local AccessResponseEnum = AmpUpsell.AmpEnums.AccessResponseEnum
local OpenAmpWizardContainer = AmpUpsell.OpenAmpWizardContainer
local AppPage = require(parent.RobloxAppEnums).AppPage
local navigateBack = require(parent.NavigationRodux).Thunks.NavigateBack
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local SocialUpsellType = require(SocialUpsell.Enum.SocialUpsellType)
local FFlagEnableAEGIS2CommsFAEUpsell = require(parent.SharedFlags).FFlagEnableAEGIS2CommsFAEUpsell
local defineFastFlag = game:DefineFastFlag("ManuallyInvokeAmpUpsell2", false)
local manuallyInvokeAmpUpsell = require(SocialUpsell.Utils.manuallyInvokeAmpUpsell)

local FStringTriggerAgeCheckUpsellIncludingVPCAmpFeature = require(parent.SharedFlags).FStringTriggerAgeCheckUpsellIncludingVPCAmpFeature
local FStringCoreContentAmpNameSpace = require(parent.SharedFlags).FStringCoreContentAmpNameSpace

local InExpAmpWizardController = AmpUpsell.InExpAmpWizardController

local featureName = if defineFastFlag
	then require(SocialUpsell.Flag.FStringCommsFAEFeatureName)
	else game:DefineFastString("CommsFAEFeatureName", "TriggerAgeVerifyRecourse")

local nameSpace = if defineFastFlag
	then require(SocialUpsell.Flag.FStringCommsFAENamespace)
	else game:DefineFastString("CommsFAENamespace", "social/Upsells")

return function(entryPointEventCtx: string?, callback, callback2, source: string?, flag: boolean?, flag2: boolean?)
	return function(object)
		if flag2 then
			local v = entryPointEventCtx or SocialUpsellType.FacialAgeEstimation .. (source or "")
			local function vpcCompletionCallback(p, _)
				if p == AccessResponseEnum.Granted then
					if callback then
						callback()
					end
				elseif callback2 then
					callback2()
				end
			end

			if FFlagEnableAEGIS2CommsFAEUpsell and flag then
				return InExpAmpWizardController.OpenAmpWizardContainerInExp(
					FStringTriggerAgeCheckUpsellIncludingVPCAmpFeature,
					vpcCompletionCallback,
					nil,
					v,
					nil,
					FStringCoreContentAmpNameSpace
				)
			end

			return object:dispatch(OpenAmpWizardContainer(
				FStringTriggerAgeCheckUpsellIncludingVPCAmpFeature,
				vpcCompletionCallback,
				nil,
				v,
				nil,
				FStringCoreContentAmpNameSpace
			))
		end

		if FFlagEnableAEGIS2CommsFAEUpsell and flag then
			local v = entryPointEventCtx or SocialUpsellType.FacialAgeEstimation
			if defineFastFlag then
				return (manuallyInvokeAmpUpsell(v, callback, callback2))
			end
			return (InExpAmpWizardController.OpenAmpWizardContainerInExp(
				featureName,
				function(p, _)
					if p == AccessResponseEnum.Granted then
						if callback then
							callback()
						end
					elseif callback2 then
						callback2()
					end
				end,
				nil,
				v,
				nil,
				nameSpace
			))
		end

		local v = {
			name = AppPage.AmpWizardContainer,
			extraProps = {
				featureName = featureName,
				nameSpace = nameSpace,
				entryPointEventCtx = entryPointEventCtx or SocialUpsellType.FacialAgeEstimation,
				metadata = { source = source },
				skipFacialAgeEstimationWebLinkModal = true,
				completionCallback = function(p, _)
					if FFlagSignalsNavP3Dispatch then
						navigationCommands.back(true)
					else
						object:dispatch(navigateBack(true))
					end
					if p == AccessResponseEnum.Granted then
						if callback then
							callback()
						end
					elseif callback2 then
						callback2()
					end
				end,
			},
		}
		if FFlagSignalsNavP3Dispatch then
			return navigationCommands.down(navigationCommands.fromLegacyPage(v))
		end
		return object:dispatch(navigateDown(v))
	end
end