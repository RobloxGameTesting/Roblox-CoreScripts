local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local React = require(parent.React)

local defineFastFlag = game:DefineFastFlag("ExpChatWaveformStaleWidthFix", false)

local WaveformAudio = require(script.Parent.WaveformAudio)
local useTickClock = require(script.Parent.useTickClock).useTickClock

local BAR_WIDTH = WaveformAudio.BAR_WIDTH
local ITEM_WIDTH = WaveformAudio.ITEM_WIDTH
local RENDER_INTERVAL = WaveformAudio.RENDER_INTERVAL

local v = {
	itemIdx = 0,
	height = 0.2,
	age = nil,
}

local function Waveform(props)
	local v2 = props.normalize == nil or props.normalize
	local bindBarStyle = props.bindBarStyle
	local onSample = props.onSample

	local state, setState = React.useState(0)

	local count = if props.isActive and state > 0 then math.ceil(state / ITEM_WIDTH) + 1 else 0

	local state2, setState2 = React.useBinding(0)
	local state3, setState3 = React.useBinding(0)

	local audioAnalyzer = WaveformAudio.useAudioAnalyzer(props.audioDeviceInput)
	local ref = React.useRef(0)
	local ref2 = React.useRef({})

	React.useEffect(function()
		table.clear(ref2.current)
		ref.current = 0
		setState2(0)
		setState3(0)
	end, { props.isActive, count, setState2, setState3 })

	useTickClock({
		intervalSec = RENDER_INTERVAL,
		enabled = props.isActive and count > 0,
		onTick = function()
			local value = state2:getValue()
			local v = value + 1
			local volume = WaveformAudio.sampleVolume(audioAnalyzer.current, ref, v2)
			local height = 0.2 + volume * 0.8

			local current = ref2.current
			current[v] = { height = height }
			current[v - count] = nil

			setState2(v)

			if onSample then
				onSample(v, height)
			end
		end,
		onFrame = function(p)
			setState3(p)
		end,
	})

	local children = React.useMemo(function()
		local children = {}
		local current = ref2.current
		for i = 1, count do
			local age = count - i
			local product = (i - 1) * ITEM_WIDTH

			local mapped = state2:map(function(value: number)
				local itemIdx = value - age
				if itemIdx <= 0 then
					return v
				end
				local entry = current[itemIdx]
				if entry == nil then
					return v
				end
				return {
					itemIdx = itemIdx,
					height = entry.height,
					age = age,
				}
			end)

			local result = bindBarStyle(mapped)

			children["Bar" .. i] = React.createElement("Frame", {
				Position = state3:map(function(value: number)
					return UDim2.new(0, product - value * ITEM_WIDTH, 0.5, 0)
				end),
				AnchorPoint = Vector2.new(0, 0.5),
				Size = mapped:map(function(value)
					return UDim2.new(0, BAR_WIDTH, value.height, 0)
				end),
				BackgroundColor3 = result:map(function(value)
					return value.color
				end),
				BackgroundTransparency = result:map(function(value)
					return value.transparency
				end),
				BorderSizePixel = 0,
			}, {
				Corner = React.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
			})
		end
		return children
	end, { count, state2, state3, bindBarStyle })

	return React.createElement("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		[React.Change.AbsoluteSize] = function(guiObject)
			local x = guiObject.AbsoluteSize.X

			if defineFastFlag or x ~= state then
				setState(x)
			end
		end,
	}, children)
end

return React.memo(Waveform)