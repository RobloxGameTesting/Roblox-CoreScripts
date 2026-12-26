local Reactions = script:FindFirstAncestor("Reactions")
local parent = Reactions.Parent

local React = require(parent.React)

local Reaction = require(Reactions.Components.Reaction)
local ReactionSize = require(Reactions.Enums.ReactionSize)
local ReactionType = require(Reactions.Enums.ReactionType)
local reactionExplosionTicker = require(Reactions.Utils.reactionExplosionTicker)
local reactionExplosionMath = require(Reactions.Utils.reactionExplosionMath)

local Medium = ReactionSize.Medium

local white = Color3.new(1, 1, 1)

local memo = React.memo(function(props)
	local result = React.useMemo(function()
		local mapped = props.progress:map(function(value)
			return reactionExplosionMath.solveParticle(value, props.particle)
		end)
		return {
			position = mapped:map(function(vector)
				return UDim2.fromOffset(vector.x, vector.y)
			end),
			rotation = mapped:map(function(value)
				return value.rotation
			end),
			scale = mapped:map(function(value)
				return value.scale
			end),
			imageStyle = mapped:map(function(value)
				return { Color3 = white, Transparency = value.transparency }
			end),
		}
	end, { props.progress, props.particle })

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = result.position,
		Rotation = result.rotation,
		Size = UDim2.fromOffset(32, 32),
	}, {
		Glyph = React.createElement(Reaction, {
			reactionType = props.reactionType,
			size = Medium,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			scale = result.scale,
			imageStyle = result.imageStyle,
		}),
	})
end)

local function ReactionExplosion(props)
	local ticker = props.ticker or reactionExplosionTicker.shared

	local particleCount = React.useMemo(function()
		return props.particleCount
			or math.random(reactionExplosionMath.MIN_PARTICLES, reactionExplosionMath.MAX_PARTICLES)
	end, { props.particleCount })

	local particles = React.useMemo(function()
		local result = {}
		for i = 1, particleCount do
			local angle = (i - 1) * (2 * math.pi / particleCount)
				+ (math.random() - 0.5) * reactionExplosionMath.ANGLE_JITTER
			local reach = reactionExplosionMath.MAX_REACH
				* (reactionExplosionMath.REACH_MIN_FACTOR + math.random() * reactionExplosionMath.REACH_RANGE)
			local sign = if math.random() < 0.5 then -1 else 1
			local spin = (reactionExplosionMath.SPIN_MIN + math.random() * reactionExplosionMath.SPIN_RANGE) * sign
			result[i] = {
				angle = angle,
				reach = reach,
				spin = spin,
				sizeScale = reactionExplosionMath.SIZE_MIN + math.random() * reactionExplosionMath.SIZE_RANGE,
			}
		end
		return result
	end, { particleCount })

	local progress, setProgress = React.useBinding(0)

	local ref = React.useRef(props.onComplete)
	ref.current = props.onComplete

	React.useLayoutEffect(function()
		local lastValue
		local flag = false
		local fn
		fn = ticker.add(function(p: number)
			if lastValue == nil then
				lastValue = p
			end
			local clamped = math.clamp((p - lastValue) / reactionExplosionMath.DURATION, 0, 1)
			setProgress(clamped)
			if clamped >= 1 and not flag then
				flag = true
				fn()
				local current = ref.current
				if current ~= nil then
					current()
				end
			end
		end)
		return fn
	end, { ticker })

	local children = {}
	for k, particle in particles do
		children[`particle_{k}`] = React.createElement(memo, {
			reactionType = props.reactionType,
			progress = progress,
			particle = particle,
		})
	end

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = props.position,
		Size = UDim2.fromOffset(0, 0),
	}, children)
end

return React.memo(ReactionExplosion)