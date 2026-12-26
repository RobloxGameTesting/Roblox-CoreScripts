local parent = script.Parent
local parent2 = parent.Parent

local ExperimentCacheManager = require(parent2.ExperimentCacheManager).ExperimentCacheManager

local defineFastInt = game:DefineFastInt("FlyoutTestVariantRollout12", -1)
local defineFastFlag = game:DefineFastFlag("EnableFlyoutIxp11", false)

local defineFastString = game:DefineFastString("FlyoutIxpLayer", "Universality.MorePage")
local defineFastString2 = game:DefineFastString("FlyoutIxpVariantKey", "flyout_side_panel_type")

local defineFastInt2 = game:DefineFastInt("IxpFlyoutControl", 0)
local defineFastInt3 = game:DefineFastInt("IxpFlyoutVariantAlternateEntry", 1)
local defineFastInt4 = game:DefineFastInt("IxpFlyoutVariantHamburger", 2)
local defineFastInt5 = game:DefineFastInt("IxpFlyoutVariantNoSubTabs", 3)
local defineFastInt6 = game:DefineFastInt("IxpFlyoutVariantRemovalRobuxIcon", 4)
local defineFastFlag2 = game:DefineFastFlag("FlyoutShowFriendsSortForCurrentVariant", false)
local defineFastFlag3 = game:DefineFastFlag("EnableFlyoutExposure", false)
local defineFastFlag4 = game:DefineFastFlag("FlyoutFacepileEnableProfileEntry", false)

local defineFastFlag5 = game:DefineFastFlag("FlyoutDisallowAlternativeEntryOnProfileEntryEnabled", false)
local FFlagSubTabRemoveFlyoutDependency = require(parent2.SharedFlags).FFlagSubTabRemoveFlyoutDependency

local defineFastFlag6 = game:DefineFastFlag("HiddenFriendsSortHeaderAddSubTabDependency", false)
local FFlagAppIaHomeSubTab = require(parent2.SharedFlags).FFlagAppIaHomeSubTab
local FFlagEnableSubTabOverride = require(parent2.SharedFlags).FFlagEnableSubTabOverride
local FFlagSubTabHideChartsForNonArgo = require(parent2.SharedFlags).FFlagSubTabHideChartsForNonArgo
local FFlagEnableChartsInFlyout = require(parent2.SharedFlags).FFlagEnableChartsInFlyout

local defineFastInt7 = game:DefineFastInt("FlyoutAmpGatedVariant", 2)
local UniversalAppPolicy = require(parent2.UniversalAppPolicy)

local layerVariables
local variant

local function getIXPVariant()
	if defineFastInt ~= -1 then
		return defineFastInt
	end
	if not defineFastFlag then
		return defineFastInt2
	end
	if layerVariables == nil then
		local defaultLayerVariables = ExperimentCacheManager.default:getLayerVariables(defineFastString)
		if defineFastFlag3 and defaultLayerVariables ~= nil then
			ExperimentCacheManager.default:logLayerExposure(defineFastString)
		end
		layerVariables = defaultLayerVariables or {}
	end
	local layerVariable = layerVariables[defineFastString2]
	if layerVariable == nil then
		return defineFastInt2
	end
	return tonumber(layerVariable)
end

local function getVariant() -- 6 equivalent calls inferred from this helper
	if variant ~= nil then
		return variant
	end

	if UniversalAppPolicy.getAppFeaturePolicies().getFlyoutSidePanelEnabled() then
		variant = defineFastInt7
	else
		variant = getIXPVariant()
	end

	return variant
end

local function isFlyoutSidePanelEnabled(): boolean -- 1 equivalent call inferred from this helper
	local variant = getVariant() -- inferred equivalent call
	return variant ~= defineFastInt2
end

local function isProfileEntryRemoved(): boolean -- 1 equivalent call inferred from this helper
	local variant = getVariant() -- inferred equivalent call
	if variant == defineFastInt4 then
		return false
	end

	if defineFastFlag4 and (variant == defineFastInt3 or variant == defineFastInt5) then
		return false
	end
	return variant ~= defineFastInt2
end

local function isChartsInFlyoutEnabled() -- 3 equivalent calls inferred from this helper
	return FFlagEnableChartsInFlyout and isFlyoutSidePanelEnabled() -- inferred equivalent call
end

local function isAlternateEntryPointEnabled()
	local variant = getVariant() -- inferred equivalent call
	if defineFastFlag5 then
		return isProfileEntryRemoved() and (variant == defineFastInt3 or variant == defineFastInt5) -- inferred equivalent call
	end
	return variant == defineFastInt3 or variant == defineFastInt5
end

local function isRobuxIconRemoved(): boolean
	local variant = getVariant() -- inferred equivalent call
	return variant == defineFastInt6
end

local function isScrollAwayEnabled(): boolean
	local variant = getVariant() -- inferred equivalent call
	return variant ~= defineFastInt2
end

local function isHomeSubTabEnabled(): boolean
	if FFlagEnableSubTabOverride then
		return true
	elseif isChartsInFlyoutEnabled() then -- inferred equivalent call
		return false
	end
	if FFlagSubTabRemoveFlyoutDependency then
		return true
	end
	local variant = getVariant() -- inferred equivalent call
	return variant == defineFastInt3 or variant == defineFastInt4
end

local function isChartsInSubTab(): boolean
	return not (FFlagSubTabHideChartsForNonArgo or isChartsInFlyoutEnabled()) -- inferred equivalent call
end
local function isFriendsSortHeaderHiddenInFlyoutIxp()
	if FFlagEnableSubTabOverride then
		return not defineFastFlag2
	elseif isChartsInFlyoutEnabled() then -- inferred equivalent call
		return false
	end
	if defineFastFlag6 then
		return FFlagAppIaHomeSubTab and not defineFastFlag2
	end
	return not defineFastFlag2
end

return {
	isFlyoutSidePanelEnabled = isFlyoutSidePanelEnabled,
	isProfileEntryRemoved = isProfileEntryRemoved,
	isFriendsSortHeaderHiddenInFlyoutIxp = isFriendsSortHeaderHiddenInFlyoutIxp,
	isAlternateEntryPointEnabled = isAlternateEntryPointEnabled,
	isRobuxIconRemoved = isRobuxIconRemoved,
	isScrollAwayEnabled = isScrollAwayEnabled,
	isHomeSubTabEnabled = isHomeSubTabEnabled,
	isChartsInSubTab = isChartsInSubTab,
	isChartsInFlyoutEnabled = isChartsInFlyoutEnabled,
}