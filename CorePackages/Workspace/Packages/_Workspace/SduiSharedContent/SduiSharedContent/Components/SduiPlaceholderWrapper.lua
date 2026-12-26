local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local Sine = Enum.EasingStyle.Sine

local set = {
	isPlaceholder = true,
	real = true,
	placeholder = true,
	transitionDurationSeconds = true,
	mountRealDuringPlaceholder = true,
	layoutOrder = true,
	zIndex = true,
	componentConfig = true,
	sduiContext = true,
	debugName = true,
	analyticsContext = true,
}

local function PlaceholderHost(data)
	local fadeOut = data.fadeOut
	local durationSeconds = data.durationSeconds
	local onFadeComplete = data.onFadeComplete

	local callback = React.useCallback(function(x: number)
		if x >= 1 then
			onFadeComplete()
		end
	end, { onFadeComplete })

	local transparencyBinding, fn = ReactOtter.useAnimatedBinding(if fadeOut then 1 else 0, callback)

	local ref = React.useRef(fadeOut)

	React.useEffect(function()
		local current = ref.current
		ref.current = fadeOut
		if current == fadeOut then
			return
		end
		fn((ReactOtter.ease(if fadeOut then 1 else 0, {
			duration = durationSeconds,
			easingStyle = Sine,
		})))
	end, { fadeOut, durationSeconds, fn })

	return React.cloneElement(data.placeholder, {
		transparencyBinding = transparencyBinding,
		zIndex = data.zIndex,
	})
end

local function SduiPlaceholderWrapper(props)
	local isPlaceholder = props.isPlaceholder == true
	local transitionDurationSeconds = props.transitionDurationSeconds or 0.15

	local state, setState = React.useState(isPlaceholder)

	React.useEffect(function()
		if isPlaceholder and not state then
			setState(true)
		end
	end, { isPlaceholder, state })

	local onFadeComplete = React.useCallback(function()
		setState(false)
	end, {})

	local mountRealDuringPlaceholder = props.mountRealDuringPlaceholder == true
	local v = not state or not isPlaceholder or mountRealDuringPlaceholder

	local real
	if v and props.real then
		local dict
		for k, v2 in props do
			if not set[k] then
				if dict == nil then
					dict = {}
				end
				dict[k] = v2
			end
		end
		real = if dict then React.cloneElement(props.real, dict) else props.real
	end

	local placeholder
	if state and props.placeholder then
		placeholder = React.createElement(PlaceholderHost, {
			placeholder = props.placeholder,
			fadeOut = not isPlaceholder,
			durationSeconds = transitionDurationSeconds,
			onFadeComplete = onFadeComplete,
			zIndex = math.huge,
		})
	end

	return React.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.layoutOrder,
		Size = UDim2.fromScale(1, 0),
		ZIndex = props.zIndex,
	}, {
		Real = real,
		Placeholder = placeholder,
	})
end

return React.memo(SduiPlaceholderWrapper)