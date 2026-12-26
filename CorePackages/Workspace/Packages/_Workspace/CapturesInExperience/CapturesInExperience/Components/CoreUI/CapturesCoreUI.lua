local Package = script.Parent.Parent.Parent
local parent = Package.Parent
local ReactUtils = require(parent.ReactUtils)

local CaptureService = game:GetService("CaptureService")

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local Signals = require(parent.Signals)
local FFlagKeepSideSheetOpenBesideMenu = require(parent.SharedFlags).FFlagKeepSideSheetOpenBesideMenu
local getSideSheetVisibility = require(parent.InExperienceSideSheetStore.getSideSheetVisibility)

local CaptureControlsView = require(Package.Components.CoreUI.CaptureControlsView)
local Constants = require(Package.Constants)
local makeVideoCaptureFailedHandler = require(Package.Utils.makeVideoCaptureFailedHandler)
local makeVideoCaptureStartFailedHandler = require(Package.Utils.makeVideoCaptureStartFailedHandler)
local ToastContainer = require(Package.Components.Common.ToastContainer)

local useCallback = React.useCallback
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useEventConnection = ReactUtils.useEventConnection
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

local function CapturesCoreUI()
	local dispatch = useDispatch()

	local state = false
	if FFlagKeepSideSheetOpenBesideMenu then
		local setState
		state, setState = React.useState(function()
			return getSideSheetVisibility(false)
		end)
		React.useEffect(function()
			return Signals.createEffect(function(p)
				setState(getSideSheetVisibility(p))
			end)
		end, {})
	end

	local result = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].Carousel.IsOpen
	end)

	local result2 = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].IsCapturesCoreGuiEnabled
	end)

	local callback = useCallback(makeVideoCaptureStartFailedHandler(dispatch), {})
	useEventConnection(CaptureService.UserVideoCaptureStartFailed, callback)

	local callback2 = useCallback(makeVideoCaptureFailedHandler(dispatch), {})
	useEventConnection(CaptureService.UserVideoCaptureFailed, callback2)

	return React.createElement(React.Fragment, {}, {
		CaptureControlsView = if result2
			then React.createElement(
				CaptureControlsView,
				if FFlagKeepSideSheetOpenBesideMenu then { isHidden = state } else nil
			)
			else nil,

		ToastsFrame = if not result
			then React.createElement("Frame", {
				Active = false,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				ZIndex = Constants.ZIndex.Toasts,
			}, {
				ToastContainer = React.createElement(ToastContainer),
			})
			else nil,
	})
end

return CapturesCoreUI