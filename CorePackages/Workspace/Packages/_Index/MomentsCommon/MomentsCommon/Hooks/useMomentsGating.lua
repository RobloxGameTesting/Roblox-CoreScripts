local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local React = require(parent.React)
local useSignalState = require(parent.SignalsReact).useSignalState
local SharedFlags = require(parent.SharedFlags)
local result = require(parent.Loggers).Logger:new("Moments.Gating")

local FFlagEnableArgus = SharedFlags.FFlagEnableArgus
local FFlagArgoEnableMoments = SharedFlags.FFlagArgoEnableMoments
local defineFastFlag = game:DefineFastFlag("DebugMomentsGating", false)

local GetMomentsCapabilities = require(MomentsCommon.Stores.GetMomentsCapabilities)

local getIsSupportedOnPlatform = require(MomentsCommon.Utils.getIsSupportedOnPlatform)

local function useMomentsGating()
	local FFlagEnableArgus2 = FFlagEnableArgus

	local momentsCapabilities = GetMomentsCapabilities(false)
	local isAmpPolicyEnabled = useSignalState(momentsCapabilities.getHasMomentsAccess)
	local signalState = useSignalState(momentsCapabilities.getIsInfluencerContentEnabled)

	local signalState2 = useSignalState(momentsCapabilities.getCanCreateMoments)

	local isSupportedOnPlatform = getIsSupportedOnPlatform()
	local v = FFlagEnableArgus2 and isAmpPolicyEnabled

	local result2 = React.useMemo(
		function()
			return {
				isMasterEnabled = FFlagEnableArgus2,
				isAmpPolicyEnabled = isAmpPolicyEnabled,
				isMomentsEnabled = v,
				isSupportedOnPlatform = isSupportedOnPlatform,
				isFlyoutEntryEnabled = v,
				isTabEnabled = FFlagArgoEnableMoments and v,
				isCreationEnabled = v and signalState2,

				platformIntegrationEnabled = v,
				influencerUploadsEnabled = v and signalState,
			}
		end,
		{
			FFlagEnableArgus2,
			isAmpPolicyEnabled,
			v,
			isSupportedOnPlatform,
			isAmpPolicyEnabled,
			signalState,
			signalState2,
		}
	)

	React.useEffect(function()
		if not defineFastFlag then
			return
		end

		result:debug(
			"Moments.Gating master={} ampPolicy={} moments={} supportedOnPlatform={} platformIntegration={} influencerUploads={} creation={} flyout={} tab={} forceAll={}",
			tostring(result2.isMasterEnabled),
			tostring(result2.isAmpPolicyEnabled),
			tostring(result2.isMomentsEnabled),
			tostring(result2.isSupportedOnPlatform),
			tostring(result2.platformIntegrationEnabled),
			tostring(result2.influencerUploadsEnabled),
			tostring(result2.isCreationEnabled),
			tostring(result2.isFlyoutEntryEnabled),
			tostring(result2.isTabEnabled),
			tostring(FFlagArgoEnableMoments)
		)
	end, { defineFastFlag, result2 })

	return result2
end

return useMomentsGating