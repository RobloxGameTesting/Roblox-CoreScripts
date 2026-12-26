local GuiService = game:GetService("GuiService")

local parent = script.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local UIBlox = require(parent2.UIBlox)

local VrCompatibility = require(parent2.VrCompatibility)
local VRConstants = VrCompatibility.VRConstants
local Panel3D = UIBlox.Core.VR.Panel3D
local Constants = UIBlox.Core.VR.Constants

local defineFastFlag = game:DefineFastFlag("RepositionInExperienceVRToasts", false)

return function(props)
	local isConfirmModalOpen = props.isConfirmModalOpen
	local isToastOpen = props.isToastOpen
	local isCoreScript = props.isCoreScript

	local toastComponent = props.ToastComponent
	local confirmationModalComponent = props.ConfirmationModalComponent

	local ref = React.useRef(nil)

	local current = GuiService.CoreGuiFolder
		and GuiService.CoreGuiFolder:FindFirstChild(VRConstants.PositionLockedPanelName)

	if current then
		ref.current = current
	else
		current = ref.current
	end
	local y = if current then current.Size.Y else 2.45

	local props2 = {
		partSize = VRConstants.ToastSize,
		offset = CFrame.lookAt(VRConstants.ToastPosition, VRConstants.DefaultCameraPosition),
		virtualScreenSize = VRConstants.ToastResolution,
		curvature = VRConstants.ToastCurvature,
		panelName = "ToastNotifications",
		hidden = not isToastOpen,
	}

	if isCoreScript then
		local tiltCallback = React.useCallback(function(p)
			if current then
				if defineFastFlag then
					return current.CFrame * CFrame.new(0, y * -0.53, y * -0.15) * CFrame.Angles(0.25, 0, 0)
				end
				return current.CFrame * CFrame.new(0, y * -0.45, y * -0.15) * CFrame.Angles(0.2, 0, 0)
			end

			return p.panelCFrame
		end, { current, y })

		props2 = {
			panelName = "ToastNotifications",
			partSize = if defineFastFlag then Vector3.new(1, 0.5, 0) else Vector3.new(1.2, 0.6, 0),
			virtualScreenSize = Vector2.new(300, 150),
			lerp = false,
			tilt = 0,
			anchoring = Constants.AnchoringTypes.Head,
			faceCamera = true,
			curvature = 0,
			alwaysOnTop = true,
			parent = GuiService.CoreGuiFolder,
			hidden = not isToastOpen,
			tiltCallback = tiltCallback,
		}
	end

	local tiltCallback = React.useCallback(function(p)
		if current then
			return current.CFrame * CFrame.new(0, 0, -0.1)
		end
		return p.panelCFrame
	end, { current })

	return React.createElement(React.Fragment, nil, {
		React.createElement(Panel3D, props2, { Toast = toastComponent }),

		React.createElement(Panel3D, {
			panelName = "ConfirmationModal",
			partSize = Vector3.new(3, 3, 0),
			virtualScreenSize = Vector2.new(600, 600),
			lerp = false,
			tilt = 0,
			anchoring = Constants.AnchoringTypes.Head,
			faceCamera = true,
			curvature = 0,
			alwaysOnTop = true,
			parent = GuiService.CoreGuiFolder,
			hidden = not isConfirmModalOpen,
			tiltCallback = tiltCallback,
		}, { DeeplinkConfirmationModal = confirmationModalComponent }),
	})
end