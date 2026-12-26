local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local MediaTypes = require(MomentsCommon.Media.MediaTypes)
local MediaPreloadProvider = require(MomentsCommon.Media.Components.MediaPreloadProvider)

local useSignalState = SignalsReact.useSignalState

local function useMomentMediaController(key: string)
	local mediaControllerProvider = MediaPreloadProvider.useMediaControllerProvider()

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			if mediaControllerProvider == nil then
				return nil
			end
			return mediaControllerProvider.getControllerMap(p)[key]
		end)
	end, { mediaControllerProvider, key })

	return useSignalState(computed)
end

return useMomentMediaController