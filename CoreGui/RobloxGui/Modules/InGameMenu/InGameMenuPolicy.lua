local CorePackages = game:GetService("CorePackages")
local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local PolicyProvider = InGameMenuDependencies.PolicyProvider
local SharedFlags = CorePackages.Workspace.Packages.SharedFlags
local GetFFlagGateEducationalPopupVisibilityViaGUAC = require(SharedFlags).GetFFlagGateEducationalPopupVisibilityViaGUAC

local memStorageService = PolicyProvider.GetPolicyImplementations.MemStorageService("app-policy")
local InGameMenuPolicy = PolicyProvider.withGetPolicyImplementation(memStorageService)

local GetFIntEducationalPopupDisplayMaxCount = require(script.Parent.Parent.Flags.GetFIntEducationalPopupDisplayMaxCount)

local isSubjectToDesktopPolicies = require(CorePackages.Workspace.Packages.SharedFlags).isSubjectToDesktopPolicies

function InGameMenuPolicy.Mapper(data)
	return {
		enableInGameHomeIcon = function()
			return isSubjectToDesktopPolicies()
		end,

		enableEducationalPopup = function()
			local nativeCloseIntercept = game:GetEngineFeature("NativeCloseIntercept")
			if isSubjectToDesktopPolicies() and nativeCloseIntercept then
				if GetFFlagGateEducationalPopupVisibilityViaGUAC() then
					if data.InExperienceCanViewEducationalPopup == nil then
						return true
					end
					return data.InExperienceCanViewEducationalPopup
				end
				return true
			end
			return false
		end,

		educationalPopupMaxDisplayCount = function()
			return isSubjectToDesktopPolicies() and GetFIntEducationalPopupDisplayMaxCount() or 0
		end,

		getGameInfoShowChatFeatures = function(): boolean
			return false
		end,

		enableFullscreenTitleBar = function()
			return data.FullscreenTitleBarEnabled or false
		end,

		getDisplayCheckboxInVoiceConsent = function()
			if data.DisplayCheckboxInVoiceConsent == nil then
				return true
			end
			return data.DisplayCheckboxInVoiceConsent
		end,
	}
end

return InGameMenuPolicy