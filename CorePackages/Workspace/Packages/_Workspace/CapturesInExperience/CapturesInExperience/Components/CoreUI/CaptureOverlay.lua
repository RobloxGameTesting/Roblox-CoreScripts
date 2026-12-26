local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local RunService = game:GetService("RunService")

local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local RoactUtils = require(parent.RoactUtils)

local Constants = require(Package.Constants)

local useAnimatedBinding = ReactOtter.useAnimatedBinding
local useBindCaptureShortcut = require(Package.Hooks.useBindCaptureShortcut)
local useEffect = React.useEffect
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useShowFlashOverlay = require(Package.Hooks.useShowFlashOverlay)
local useTopbarInsetHeight = require(Package.Hooks.useTopbarInsetHeight)

local instant = ReactOtter.instant
local spring = ReactOtter.spring

local function CaptureOverlay(_)
	useBindCaptureShortcut()

	local topbarInsetHeight = useTopbarInsetHeight()

	local visible = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].IsOverlayActive
	end)

	local showFlashOverlay, fn = useShowFlashOverlay()
	local animatedBinding, fn2 = useAnimatedBinding(1)

	useEffect(function()
		if showFlashOverlay then
			fn()

			fn2((instant(0)))

			task.defer(function()
				RunService.RenderStepped:Wait()
				RunService.RenderStepped:Wait()
				fn2(spring(1))
			end)
		end
	end, { showFlashOverlay })

	return React.createElement("Frame", {
		Active = false,
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = if showFlashOverlay then animatedBinding else 1,
		Position = UDim2.fromOffset(0, -topbarInsetHeight),
		Size = UDim2.new(1, 0, 1, topbarInsetHeight),
		Visible = visible,
		ZIndex = Constants.ZIndex.Entrypoint,
	}, {})
end

return CaptureOverlay