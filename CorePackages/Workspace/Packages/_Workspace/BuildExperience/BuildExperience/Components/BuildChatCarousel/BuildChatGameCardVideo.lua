local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local getVideoFillSize = require(script.Parent.getVideoFillSize)

local View = Foundation.View

local function BuildChatGameCardVideo(props)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local size, setSize = React.useState(nil)

	local onAbsoluteSizeChanged = React.useCallback(function()
		local current = ref.current
		local refCurrent = ref2.current
		if current == nil or refCurrent == nil then
			return
		end
		local resolution = refCurrent.Resolution
		if current.AbsoluteSize.X == 0 or resolution.X == 0 or resolution.Y == 0 then
			return
		end
		setSize(getVideoFillSize(current.AbsoluteSize, resolution))
	end, {})

	local callback = React.useCallback(function()
		onAbsoluteSizeChanged()
		props.onLoaded()
	end, { onAbsoluteSizeChanged, props.onLoaded })

	React.useEffect(function()
		local current = ref2.current
		return function()
			if current ~= nil then
				current.Video = ""
			end
		end
	end, {})

	React.useEffect(function()
		local current = ref2.current
		if current == nil then
			return
		end
		if not props.isPlaying then
			current.Playing = false
			current.TimePosition = 0
			return
		end

		local thread
		local play
		local function retryIfRefused() -- 1 equivalent call inferred from this helper
			if not current.Playing and thread == nil then
				thread = task.delay(0.25, play)
			end
		end
		function play()
			thread = nil
			current.Playing = true
			retryIfRefused() -- inferred equivalent call
		end
		local playingChangedConnection = current:GetPropertyChangedSignal("Playing"):Connect(retryIfRefused)
		thread = task.defer(play)

		return function()
			playingChangedConnection:Disconnect()
			if thread ~= nil then
				task.cancel(thread)
			end
		end
	end, { props.isPlaying })

	return React.createElement(View, {
		tag = "size-full",
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		ref = ref,
	}, {
		VideoFrame = React.createElement("VideoFrame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Looped = true,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = size or UDim2.fromScale(1, 1),

			Visible = size ~= nil,
			Video = props.video,
			Volume = 0,
			ref = ref2,
			[React.Change.Resolution] = onAbsoluteSizeChanged,
			[React.Event.Loaded] = callback,
		}),
	})
end

return BuildChatGameCardVideo