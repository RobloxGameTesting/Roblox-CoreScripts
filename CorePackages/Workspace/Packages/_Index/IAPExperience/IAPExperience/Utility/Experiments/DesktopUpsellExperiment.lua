local parent = script.Parent.Parent.Parent.Parent
local IXPServiceWrapper = require(parent.IXPServiceWrapper).IXPServiceWrapper

local defineFastFlag = game:DefineFastFlag("NewUpsellModalExperimentForDesktopV2", false)

local defineFastString = game:DefineFastString(
	"DesktopUpsellIXPLayer",
	"Payments.Optimization.InExperienceUpsell.Desktop.UI"
)

local variants = {
	Control = 0,
	OpenRobuxStore = 1,
	OpenPaymentsPage = 2,
}

local function getVariant() -- 1 equivalent call inferred from this helper
	if not defineFastFlag then
		return variants.Control
	end

	local layerData = IXPServiceWrapper:GetLayerData(defineFastString)
	if not layerData or layerData.newUpsellModalVariant == nil then
		return variants.Control
	end

	return layerData.newUpsellModalVariant
end

local function logExposure() -- 1 equivalent call inferred from this helper
	if not defineFastFlag then
		return
	end
	IXPServiceWrapper:LogUserLayerExposure(defineFastString)
end

local function shouldShowNewModal(): boolean
	logExposure() -- inferred equivalent call
	return getVariant() ~= variants.Control -- inferred equivalent call
end

return {
	variants = variants,
	getVariant = getVariant,
	logExposure = logExposure,
	shouldShowNewModal = shouldShowNewModal,
}