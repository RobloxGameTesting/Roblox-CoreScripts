local SharedExperimentDefinition = script:FindFirstAncestor("SharedExperimentDefinition")
local parent = SharedExperimentDefinition.Parent
local ExperimentCacheManager = require(parent.ExperimentCacheManager).ExperimentCacheManager

local defineFastString = game:DefineFastString("LuaAppIECVRLayerName", "PlatformExcellence.VR.SpatialUI")
local defineFastString2 = game:DefineFastString("LuaAppIECVRVariantKey", "spatial_ui_type")
local defineFastInt = game:DefineFastInt("LuaAppIECVRVariantNoSpatialUI", 0)
local defineFastInt2 = game:DefineFastInt("LuaAppIECVRVariantSpatialUIWithDragging", 1)
local defineFastInt3 = game:DefineFastInt("LuaAppIECVRVariantSpatialUIWithoutDragging", 2)

local defineFastInt4 = game:DefineFastInt("LuaAppIECVRVariantSpatialUIMovePanelToCenter", 3)

local defineFastFlag = game:DefineFastFlag("LuaAppIECVRIxpEnabled8", false)

local FFlagEnableUIManagerPackgify = require(parent.SharedFlags).FFlagEnableUIManagerPackgify

local isSpatialUIScalingFixEnabled = game:DefineFastFlag("EnableSpatialUIScalingFix", false)
local isSpatialUICameraTypeFixEnabled = game:DefineFastFlag("EnableSpatialUICameraTypeFix8", false)

local defineFastFlag2 = game:DefineFastFlag("LuaAppIECVREnabled8", false)
local defineFastFlag3 = game:DefineFastFlag("SpatialUIEnableDrag8", false)
local defineFastFlag4 = game:DefineFastFlag("SpatialUIEnableMovePanelToCenter8", false)
local defineFastFlag5 = game:DefineFastFlag("EnableSpatialUIPlaceFilter", false)

local class = {}

class.__index = class

function class.new()
	local self = { _layer_data = nil }
	setmetatable(self, class)
	return self
end

function class:getIXPVariant()
	if self._layer_data == nil then
		self._layer_data = ExperimentCacheManager.default:getLayerVariables(defineFastString) or {}
	end
	local v = self._layer_data[defineFastString2] or nil
	if v == nil then
		return defineFastInt
	end
	return tonumber(v)
end

function class.isDependencyFlagsEnabled()
	return FFlagEnableUIManagerPackgify and not defineFastFlag5
end

function class:isInExperienceUIVREnabled(): boolean
	if not self:isDependencyFlagsEnabled() then
		return false
	end
	if defineFastFlag2 then
		return true
	end
	if not defineFastFlag then
		return false
	end
	local ixpVariant = self:getIXPVariant()
	return ixpVariant ~= defineFastInt
end

function class:isDraggingAllowed()
	if not self:isInExperienceUIVREnabled() then
		return false
	end
	if defineFastFlag3 then
		return not defineFastFlag4
	end
	if defineFastFlag4 then
		return false
	end

	local ixpVariant = self:getIXPVariant()
	if ixpVariant == defineFastInt2 then
		return true
	elseif ixpVariant == defineFastInt3 then
		return false
	elseif ixpVariant == defineFastInt4 then
		return false
	end
	return defineFastFlag3
end

function class:isMovePanelToCenter(): boolean
	if not self:isInExperienceUIVREnabled() then
		return false
	end
	if defineFastFlag4 then
		return true
	end
	local ixpVariant = self:getIXPVariant()
	return ixpVariant == defineFastInt4
end

function class:isSpatialUICameraTypeFixEnabled()
	return isSpatialUICameraTypeFixEnabled
end

function class:isSpatialUIScalingFixEnabled()
	return isSpatialUIScalingFixEnabled
end

local object = class.new()
return object