local TrustAndSafetyIxp = script:FindFirstAncestor("TrustAndSafetyIxp")
local parent = TrustAndSafetyIxp.Parent

local GetFFlagReportAnythingAnnotationIXP = require(parent.SharedFlags).GetFFlagReportAnythingAnnotationIXP

local GetFStringReportAnythingAnnotationIXPLayerName = require(parent.SharedFlags).GetFStringReportAnythingAnnotationIXPLayerName

local GetFFlagForceReportAnythingAnnotationEnabled = require(TrustAndSafetyIxp.Flags.GetFFlagForceReportAnythingAnnotationEnabled)
local IXPServiceWrapper = require(parent.IxpServiceWrapper).IXPServiceWrapper
local result = require(parent.CoreScriptsInitializer).CoreLogger:new(script.Name)

local TrustAndSafetyIXPManager = {}
TrustAndSafetyIXPManager.__index = TrustAndSafetyIXPManager

function TrustAndSafetyIXPManager.new(ixpServiceWrapper)
	local self = {
		_ixpServiceWrapper = ixpServiceWrapper or IXPServiceWrapper,
		_initialized = false,
		_ixpInitialized = false,
		_optionalScreenshotEnabled = false,
		_reportAnythingExperienceEnabled = false,
		_reportAnythingAvatarEnabled = false,
		_callbacks = {},
	}
	setmetatable(self, TrustAndSafetyIXPManager)
	return self
end

function TrustAndSafetyIXPManager:getReportAnythingExperienceEnabled()
	if GetFFlagForceReportAnythingAnnotationEnabled() then
		return true
	end
	return self._reportAnythingExperienceEnabled or self._optionalScreenshotEnabled
end

function TrustAndSafetyIXPManager:getReportAnythingAvatarEnabled()
	if GetFFlagForceReportAnythingAnnotationEnabled() then
		return true
	end
	return self._reportAnythingAvatarEnabled or self._optionalScreenshotEnabled
end

function TrustAndSafetyIXPManager:waitForInitialization(callback)
	if self._ixpInitialized then
		callback()
	else
		table.insert(self._callbacks, callback)
	end
end

function TrustAndSafetyIXPManager:initialize()
	if self._initialized then
		return
	end
	self._initialized = true

	local function invokeCallbacks()
		for _, callback in ipairs(self._callbacks) do
			callback()
		end
		self._callbacks = {}
	end

	if not GetFFlagReportAnythingAnnotationIXP() then
		self._ixpInitialized = true
		invokeCallbacks()
		return
	end

	task.spawn(function()
		self._ixpServiceWrapper:WaitForInitialization()
		local layerData = self._ixpServiceWrapper:GetLayerData(GetFStringReportAnythingAnnotationIXPLayerName())
		if layerData then
			self._optionalScreenshotEnabled = layerData.OptionalScreenshotEnabled or false
			self._reportAnythingExperienceEnabled = layerData.OptionalScreenshotExperience or false
			self._reportAnythingAvatarEnabled = layerData.OptionalScreenshotAvatar or false
		end

		result:debug(
			"RA Optional Screenshot enabled (Avatar and/or Experience) or Select In Scene enabled? Both Avatar and Exp: {}, Exp: {}, Avatar: {}, Select in Scene: {}. Invoking {} callbacks.",
			self._optionalScreenshotEnabled,
			self._reportAnythingExperienceEnabled,
			self._reportAnythingAvatarEnabled,
			self._selectInSceneEnabled,
			#self._callbacks
		)

		self._ixpInitialized = true
		invokeCallbacks()
	end)
end

TrustAndSafetyIXPManager.default = TrustAndSafetyIXPManager.new()
return TrustAndSafetyIXPManager