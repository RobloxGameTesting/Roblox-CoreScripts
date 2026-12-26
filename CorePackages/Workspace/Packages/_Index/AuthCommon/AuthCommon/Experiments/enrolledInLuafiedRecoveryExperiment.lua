local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local IXPServiceWrapper = require(parent.IXPServiceWrapper).IXPServiceWrapper
local AppBtidLayers = require(parent.ExperimentLayers).AppBtidLayers

local function enrolledInLuafiedRecoveryExperiment()
	local btidLayerData = IXPServiceWrapper:GetBTIDLayerData(AppBtidLayers.AccountRecoveryUILayer)
	IXPServiceWrapper:LogBrowserTrackerLayerExposure(AppBtidLayers.AccountRecoveryUILayer)
	if not btidLayerData then
		return false
	end
	return btidLayerData.shouldShowLuafiedRecoveryFlow or false
end

return enrolledInLuafiedRecoveryExperiment