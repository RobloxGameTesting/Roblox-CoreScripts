local AmpUpsell = script:FindFirstAncestor("AmpUpsell")
local parent = AmpUpsell.Parent

local React = require(parent.React)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local AppAmpWizardLaunchBridge = require(AmpUpsell.Common.AppAmpWizardLaunchBridge)
local OpenAmpWizardContainer = require(AmpUpsell.Common.OpenAmpWizardContainer)

local function AmpWizardLaunchReceiver()
	local dispatch = useDispatch()

	React.useEffect(function()
		local result = AppAmpWizardLaunchBridge.subscribe(function(data)
			dispatch(
				OpenAmpWizardContainer(
					data.featureName,
					data.completionCallback or function() end,
					data.recourseData,
					data.entryPointEventCtx,
					data.extraParameters,
					data.nameSpace,
					nil,
					nil,
					nil,
					data.usePrologue,
					data.prologueOptions
				)
			)
		end)
		return function()
			result:disconnect()
		end
	end, { dispatch })

	return nil
end

return AmpWizardLaunchReceiver