local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local UserInputService = game:GetService("UserInputService")

local React = require(parent.React)
local useBrowserTrackerExperiment = require(parent.RoactAppExperiment).useBrowserTrackerExperiment
local useIXPService = require(parent.RoactAppExperiment).useIXPService
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local useUiModeInfo = require(parent.RobloxAppHooks).useUiModeInfo
local UiMode = require(parent.RobloxAppEnums).UiMode
local isPioneerLaunch = require(parent.PioneerUtils).isPioneerLaunch
local AppBtidLayers = require(parent.ExperimentLayers).AppBtidLayers
local FFlagGoogleAppleSsoDesktop = require(AuthCommon.Flags.FFlagGoogleAppleSsoDesktop)
local FFlagEnableAccountSwitchSsoLogin = require(parent.SharedFlags).FFlagEnableAccountSwitchSsoLogin

local defineFastInt = game:DefineFastInt("DebugAuthEntryVariantOverride", -1)

local UniversalAppAuthEntryLayer = AppBtidLayers.UniversalAppAuthEntryLayer

local authEntryVariant = {
	Control = 0,
	Foundation = 1,
	FoundationSso = 2,
}

local function resolveAuthEntryVariant(browserTrackerExperiment, flag: boolean, defineFastInt: number?) -- 1 equivalent call inferred from this helper
	local v = if defineFastInt ~= nil and defineFastInt >= 0 then defineFastInt else browserTrackerExperiment
	if flag and (v == authEntryVariant.Foundation or v == authEntryVariant.FoundationSso) then
		return v
	end
	return authEntryVariant.Control
end

local function isPlatformInPopulation(platform) -- 1 equivalent call inferred from this helper
	if platform == Enum.Platform.Windows or platform == Enum.Platform.OSX then
		return FFlagGoogleAppleSsoDesktop
	end
	return platform == Enum.Platform.IOS or platform == Enum.Platform.Android
end

local function useAuthEntryVariant(p, flag: boolean?)
	local ixpService = useIXPService()
	local browserTrackerExperiment = useBrowserTrackerExperiment({ UniversalAppAuthEntryLayer }, function(p)
		return (p[UniversalAppAuthEntryLayer] or {}).authEntryVariant
	end, false)

	local isInitialized = ixpService:GetBrowserTrackerStatusForLayer(UniversalAppAuthEntryLayer) == Enum.IXPLoadingStatus.Initialized
	local appPolicy = useAppPolicy(function(p)
		return p.getExcludeExternalIdentityLogin() or p.getUseVNGUserAgreementPopup()
	end)
	local uiMode = useUiModeInfo().uiMode
	local ref = React.useRef(false)
	local flag2 = not FFlagEnableAccountSwitchSsoLogin or flag ~= false
	local v = isPlatformInPopulation(p or UserInputService:GetPlatform()) -- inferred equivalent call
		and uiMode ~= UiMode.TenFoot
		and uiMode ~= UiMode.VR
		and not appPolicy
		and not isPioneerLaunch()

	React.useEffect(function()
		if flag2 and v and isInitialized and not ref.current then
			ref.current = true
			ixpService:LogBrowserTrackerLayerExposure(UniversalAppAuthEntryLayer)
		end
	end, { ixpService, v, isInitialized, flag2 })

	return resolveAuthEntryVariant(browserTrackerExperiment, v, defineFastInt) -- inferred equivalent call
end

return {
	AuthEntryVariant = authEntryVariant,
	resolveAuthEntryVariant = resolveAuthEntryVariant,
	useAuthEntryVariant = useAuthEntryVariant,
}