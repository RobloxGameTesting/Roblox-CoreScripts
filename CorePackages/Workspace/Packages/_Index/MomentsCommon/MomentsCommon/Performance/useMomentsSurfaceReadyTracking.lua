local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local MediaTypes = require(MomentsCommon.Media.MediaTypes)
local useHasPresentedFrame = require(MomentsCommon.Media.useHasPresentedFrame)
local MomentsSurfaceLoadManager = require(script.Parent.MomentsSurfaceLoadManager)
local CaptureKind = require(MomentsCommon.Enums.CaptureKind)

local function useMomentsSurfaceReadyTracking(data)
	local controller = data.controller
	local isVideo = data.isVideo
	local enabled = data.enabled

	local ref = React.useRef(nil)

	local hasPresentedFrame = useHasPresentedFrame(controller, enabled and isVideo)

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			if controller == nil then
				return nil
			end
			return controller.getState(p).readiness
		end)
	end, { controller })
	local signalState = SignalsReact.useSignalState(computed)

	local v = if isVideo then hasPresentedFrame else signalState == "Ready"

	React.useEffect(function()
		if enabled and v and controller ~= nil and ref.current ~= controller then
			ref.current = controller
			MomentsSurfaceLoadManager.markSurfaceReady(if isVideo then CaptureKind.Video else CaptureKind.Screenshot)
		end
	end, { enabled, v, isVideo, controller })
end

return useMomentsSurfaceReadyTracking