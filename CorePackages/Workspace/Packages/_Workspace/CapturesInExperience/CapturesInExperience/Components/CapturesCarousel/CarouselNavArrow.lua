local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local SocialCommon = require(parent.SocialCommon)
local UIBlox = require(parent.UIBlox)
local ReactUtils = require(parent.ReactUtils)

local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local InputUtilities = SocialCommon.Utils.InputUtilities

local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useEventConnection = ReactUtils.useEventConnection
local useStyle = UIBlox.Core.Style.useStyle

local CarouselNavigated = require(Package.Thunks.CarouselNavigated)
local Constants = require(Package.Constants)
local EventNames = require(Package.Analytics.EventNames)
local useAnalytics = require(Package.Analytics.useAnalytics)

local iconsactionscycleLeft = Images["icons/actions/cycleLeft"]
local iconsactionscycleRight = Images["icons/actions/cycleRight"]

local function CarouselNavArrow(props)
	local analytics = useAnalytics()
	local dispatch = useDispatch()
	local style = useStyle()

	local ref = React.useRef(nil)

	local isLeft = props.direction == Constants.CarouselDirection.Left

	local vector2 = if isLeft then Vector2.new(0, 0.5) else Vector2.new(1, 0.5)
	local image = if isLeft then iconsactionscycleLeft else iconsactionscycleRight
	local udim = if isLeft then UDim2.fromScale(0, 0.5) else UDim2.fromScale(1, 0.5)

	React.useEffect(function()
		return function()
			if ref.current then
				ref.current:Disconnect()
				ref.current = nil
			end
		end
	end, {})

	React.useEffect(function()
		if props.isDisabled and ref.current then
			ref.current:Disconnect()
			ref.current = nil
		end
	end, { props.isDisabled })

	local callback = React.useCallback(function(_, input)
		if props.isDisabled then
			return
		end

		if input.UserInputState ~= Enum.UserInputState.Begin then
			return
		end

		if not InputUtilities.isActivationInput(input) then
			return
		end

		if ref.current then
			ref.current:Disconnect()
			ref.current = nil
		end

		analytics.fireEvent(EventNames.CapturesCarouselNavigated, { direction = props.direction })
		dispatch(CarouselNavigated(props.direction))

		local lastTime = tick()
		local startTime = lastTime

		ref.current = RunService.RenderStepped:Connect(function(_)
			local elapsed = tick() - startTime
			local duration = math.max(0.5 / elapsed, 0.15)

			if tick() - lastTime > duration then
				analytics.fireEvent(EventNames.CapturesCarouselNavigated, {
					direction = props.direction,
				})
				dispatch(CarouselNavigated(props.direction))
				lastTime = tick()
			end
		end)
	end, { props.isDisabled })

	local callback2 = React.useCallback(function(_, p)
		if InputUtilities.isActivationInput(p) and ref.current then
			ref.current:Disconnect()
			ref.current = nil
		end
	end, {})

	useEventConnection(UserInputService.InputEnded, function(p)
		if InputUtilities.isActivationInput(p) and ref.current then
			ref.current:Disconnect()
			ref.current = nil
		end
	end)

	return React.createElement("TextButton", {
		AnchorPoint = vector2,
		BackgroundTransparency = 1,
		Position = udim,
		Size = props.Size,
		Text = "",
		ZIndex = props.ZIndex,
		Visible = not props.isDisabled,
		[React.Event.InputBegan] = callback,
		[React.Event.InputEnded] = callback2,
	}, {
		Arrow = React.createElement(ImageSetLabel, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = image,
			ImageColor3 = style.Theme.IconEmphasis.Color,
			ImageTransparency = style.Theme.IconEmphasis.Transparency,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(36, 36),
		}),
	})
end

return CarouselNavArrow