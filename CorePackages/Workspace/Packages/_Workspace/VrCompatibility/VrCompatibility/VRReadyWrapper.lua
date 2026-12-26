local Package = script.Parent.Parent

local React = require(Package.React)
local Roact = require(Package.Roact)
local UIBlox = require(Package.UIBlox)
local SharedFlags = require(Package.SharedFlags)
local Panel3D = UIBlox.Core.VR.Panel3D
local useIsFPSAtTarget = require(Package.SplashScreenManager).useIsFPSAtTarget

local RoundedCornersFrame = require(script.Parent.RoundedCornersFrame)
local LuauPolyfill = require(Package.LuauPolyfill)
local Object = LuauPolyfill.Object
local Responsive = require(Package.Responsive)
local useIsSpatial = Responsive.useIsSpatial
local GetFFlagEnableVRWrapperTransparency = SharedFlags.GetFFlagEnableVRWrapperTransparency

local ROUNDED_CORNER_RADIUS = require(script.Parent.Constants).ROUNDED_CORNER_RADIUS

local function VRReadyWrapper(data)
	local isFPSAtTarget = useIsFPSAtTarget()
	local props = Object.assign({}, data.vrProps, { hidden = data.vrProps.hidden or not isFPSAtTarget })
	local isSpatial = useIsSpatial()
	if isSpatial then
		local children
		if props.roundedCornersFrameColor then
			children = {
				RoundedFrame = Roact.createElement(
					RoundedCornersFrame,
					{
						cornerRadius = ROUNDED_CORNER_RADIUS / (384 / (props.virtualScreenSize.X / props.partSize.X)),
						backgroundColor = props.roundedCornersFrameColor,
						backgroundTransparency = GetFFlagEnableVRWrapperTransparency() and props.backgroundTransparency
							or 0,
					},
					data[Roact.Children]
				),
			}
		else
			children = data[Roact.Children]
		end

		return React.createElement(Panel3D, props, children)
	end
	return React.createElement(data.component, data.props, data[Roact.Children])
end

return VRReadyWrapper