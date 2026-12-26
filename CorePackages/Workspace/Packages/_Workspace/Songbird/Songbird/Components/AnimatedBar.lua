local Songbird = script:FindFirstAncestor("Songbird")

local Cryo = require(Songbird.Parent.Cryo)
local React = require(Songbird.Parent.React)
local ReactOtter = require(Songbird.Parent.ReactOtter)
local Foundation = require(Songbird.Parent.Foundation)

local useCallback = React.useCallback
local useEffect = React.useEffect
local useTokens = Foundation.Hooks.useTokens

local v = {
	heightRange = NumberRange.new(0.3, 1),
	width = UDim.new(1, 0),
	isMoving = true,
	staticHeight = 0.5,
}

local random = Random.new()

local function AnimatedBar(p)
	local joined = Cryo.Dictionary.join(v, p)
	local tokens = useTokens()

	local callback = useCallback(function()
		return random:NextNumber(joined.heightRange.Min, joined.heightRange.Max)
	end, { joined.heightRange })

	local animatedBinding, fn = ReactOtter.useAnimatedBinding(callback())

	useEffect(function()
		local running = true

		task.spawn(function()
			while running do
				local v = if joined.isMoving then callback() else joined.staticHeight

				fn(ReactOtter.ease(v, {
					easingStyle = Enum.EasingStyle.Linear,
					duration = 0.25,
				}))

				task.wait(0.25)
			end
		end)

		return function()
			running = false
		end
	end, { fn, joined.isMoving, joined.staticHeight })

	return React.createElement("Frame", {
		LayoutOrder = joined.layoutOrder,
		Size = animatedBinding:map(function(scale: number)
			return UDim2.new(joined.width, UDim.new(scale, 0))
		end),
		BorderSizePixel = 0,
		BackgroundColor3 = tokens.Color.ActionSubEmphasis.Background.Color3,
	}, {
		Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
	})
end

return AnimatedBar