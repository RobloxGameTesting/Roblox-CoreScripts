local parent = script.Parent.Parent
local parent2 = parent.Parent

local PolicyProvider = require(parent2.PolicyProvider)

local policyImplementation = PolicyProvider.GetPolicyImplementations.MemStorageService("app-policy")
local CapturesPolicy = PolicyProvider.withGetPolicyImplementation(policyImplementation)

function CapturesPolicy.Mapper(options)
	return {
		eligibleForCapturesFeature = function()
			return options.EligibleForCapturesFeature or false
		end,
		eligibleForVideoCapture = function()
			return options.EligibleForVideoCapture or false
		end,
		enableCapturesBulkManagement = function()
			return options.EnableCapturesBulkManagement or false
		end,
		enableShareCaptureCTA = function()
			return options.EnableShareCaptureCTA or false
		end,
		hasVideoCaptureCapability = function()
			return options.HasVideoCaptureCapability or false
		end,
	}
end

CapturesPolicy.PolicyImplementation = policyImplementation

return CapturesPolicy