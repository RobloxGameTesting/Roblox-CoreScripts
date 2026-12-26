local TweenService = game:GetService("TweenService")

local CameraMath = require(script.Parent.CameraMath)
local Constants = require(script.Parent.Constants)
local RotationMode = require(script.Parent.Enums.RotationMode)
local Types = require(script.Parent.Types)

local function isSameState(a, b): boolean -- 2 equivalent calls inferred from this helper
	return a.target == b.target
		and a.radius == b.radius
		and a.yawDeg == b.yawDeg
		and a.pitchDeg == b.pitchDeg
		and a.zoomScale == b.zoomScale
		and a.pan == b.pan
end

local function createCameraController(data)
	local framing = data.framing
	local interaction = data.interaction
	local onChanged = data.onChanged

	local instance
	local v
	local state
	local v2

	local function withYaw(currentState, yawDeg: number) -- 2 equivalent calls inferred from this helper
		return {
			target = currentState.target,
			radius = currentState.radius,
			yawDeg = yawDeg,
			pitchDeg = currentState.pitchDeg,
			zoomScale = currentState.zoomScale,
			pan = currentState.pan,
		}
	end

	local function getFieldOfViewDeg() -- 2 equivalent calls inferred from this helper
		return framing.fieldOfViewDeg or Constants.DefaultFieldOfViewDeg
	end

	local function getRotationMode() -- 1 equivalent call inferred from this helper
		return interaction.rotation or RotationMode.Yaw
	end

	local function clampZoomScale(zoomScale: number): number -- 1 equivalent call inferred from this helper
		local zoom = interaction.zoom
		if not zoom then
			return 1
		end
		return math.clamp(zoomScale, zoom.minScale, zoom.maxScale)
	end

	local function clampPan(pan: Vector2, radius: number) -- 1 equivalent call inferred from this helper
		local pan2 = interaction.pan
		if not pan2 then
			return Vector2.zero
		end
		return CameraMath.clampPan(pan, radius, pan2.maxOffsetScale)
	end

	local function clampState(data)
		return {
			target = data.target,
			radius = data.radius,
			yawDeg = CameraMath.clampYawDeg(data.yawDeg, interaction.yawLimitsDeg),
			pitchDeg = CameraMath.clampPitchDeg(data.pitchDeg, interaction.pitchLimitsDeg),
			zoomScale = clampZoomScale(data.zoomScale), -- inferred equivalent call
			pan = clampPan(data.pan, data.radius), -- inferred equivalent call
		}
	end

	local function resolveBounds()
		local v3 = v or { kind = "model" }
		local padding = framing.padding or Constants.DefaultPadding
		if v3.kind == "parts" then
			return CameraMath.getPartsBounds(v3.parts), v3.padding or padding
		elseif v3.kind == "box" then
			return { cframe = v3.cframe, size = v3.size }, v3.padding or padding
		end
		if not instance then
			return nil, padding
		end
		local cframe, size = instance:GetBoundingBox()
		return { cframe = cframe, size = size }, padding
	end

	local function computeFocusedState(flag: boolean)
		local bounds, v3 = resolveBounds()
		if not bounds then
			return nil
		end
		local v4 = v or { kind = "model" }
		local yawDeg = if flag and state then state.yawDeg else framing.initialYawDeg or 0
		local pitchDeg = if flag and state then state.pitchDeg else framing.initialPitchDeg or 0
		return clampState({
			target = bounds.cframe.Position,
			radius = CameraMath.getBoundsRadius(bounds.size, v3),
			yawDeg = v4.yawDeg or yawDeg,
			pitchDeg = v4.pitchDeg or pitchDeg,
			zoomScale = 1,
			pan = Vector2.zero,
		})
	end

	local function startTransition(to, data)
		local currentState = state
		if to == nil or currentState == nil or data == nil or data.duration <= 0 then
			v2 = nil
			state = to
			onChanged()
			return
		end
		local wrapYaw = interaction.yawLimitsDeg == nil
		local v
		if wrapYaw then
			v = CameraMath.wrapDeg(to.yawDeg - currentState.yawDeg)
		else
			v = to.yawDeg - currentState.yawDeg
		end
		v2 = {
			from = withYaw(currentState, to.yawDeg - v), -- inferred equivalent call
			to = to,
			elapsed = 0,
			duration = data.duration,
			easingStyle = data.easingStyle or Constants.DefaultTransitionEasingStyle,
			easingDirection = data.easingDirection or Constants.DefaultTransitionEasingDirection,
			wrapYaw = wrapYaw,
			startAlpha = 0,
			startEased = 0,
		}
		onChanged()
	end

	local function cancelTransition() -- 4 equivalent calls inferred from this helper
		v2 = nil
	end

	local function getEased(p, p2: number) -- 2 equivalent calls inferred from this helper
		return TweenService:GetValue(p2, p.easingStyle, p.easingDirection)
	end

	local function getProgress(p, p2: number) -- 2 equivalent calls inferred from this helper
		local remaining = 1 - p.startEased
		if remaining >= 0.1 then
			return (getEased(p, p2) - p.startEased) / remaining -- inferred equivalent call
		end
		local remaining2 = 1 - (p2 - p.startAlpha) / (1 - p.startAlpha)
		return 1 - remaining2 * remaining2
	end

	local function getSteppedState(data, p: number)
		local from, to = data.from, data.to
		local lerpedState = CameraMath.lerpState(from, to, getProgress(data, p), false) -- inferred equivalent call

		return clampState({
			target = lerpedState.target,
			radius = math.max(lerpedState.radius, math.min(from.radius, to.radius)),
			yawDeg = if data.wrapYaw then CameraMath.wrapDeg(lerpedState.yawDeg) else lerpedState.yawDeg,
			pitchDeg = lerpedState.pitchDeg,
			zoomScale = lerpedState.zoomScale,
			pan = lerpedState.pan,
		})
	end

	local function retarget(state2, to)
		local currentState = state
		local startAlpha = state2.elapsed / state2.duration
		local to2 = state2.to
		local wrapYaw = interaction.yawLimitsDeg == nil
		state2.to = to
		if not currentState or startAlpha >= 1 then
			return
		end

		if
			wrapYaw == state2.wrapYaw
			and isSameState(to, to2) -- inferred equivalent call
			and isSameState(getSteppedState(state2, startAlpha), currentState) -- inferred equivalent call
		then
			return
		end
		local v = to.yawDeg - currentState.yawDeg
		if wrapYaw then
			local from = state2.from
			local sum = from.yawDeg + (to2.yawDeg - from.yawDeg) * getProgress(state2, startAlpha) -- inferred equivalent call
			local difference = to2.yawDeg - sum
			v = difference + CameraMath.wrapDeg(CameraMath.wrapDeg(v) - difference)
		end
		state2.from = withYaw(currentState, to.yawDeg - v) -- inferred equivalent call
		state2.wrapYaw = wrapYaw
		state2.startAlpha = startAlpha
		state2.startEased = getEased(state2, startAlpha) -- inferred equivalent call
	end

	local function refit()
		local currentState = state
		local bounds, v = resolveBounds()
		local state2 = v2
		if state2 and bounds then
			local to = state2.to
			retarget(
				state2,
				clampState({
					target = bounds.cframe.Position,
					radius = CameraMath.getBoundsRadius(bounds.size, v),
					yawDeg = to.yawDeg,
					pitchDeg = to.pitchDeg,
					zoomScale = to.zoomScale,
					pan = to.pan,
				})
			)
			onChanged()
			return
		end
		cancelTransition() -- inferred equivalent call
		if not bounds then
			state = nil
		elseif currentState then
			local boundsRadius = CameraMath.getBoundsRadius(bounds.size, v)
			state = clampState({
				target = bounds.cframe.Position,
				radius = boundsRadius,
				yawDeg = currentState.yawDeg,
				pitchDeg = currentState.pitchDeg,
				zoomScale = currentState.zoomScale,
				pan = currentState.pan,
			})
		else
			state = computeFocusedState(false)
		end
		onChanged()
	end

	return {
		setOptions = function(options, options2)
			local flag = (options.padding or Constants.DefaultPadding) ~= (framing.padding or Constants.DefaultPadding)
			framing = options
			interaction = options2

			local bounds
			local defaultPadding = Constants.DefaultPadding
			if flag then
				bounds, defaultPadding = resolveBounds()
			end
			local function withOptions(data)
				return clampState({
					target = data.target,
					radius = if bounds then CameraMath.getBoundsRadius(bounds.size, defaultPadding) else data.radius,
					yawDeg = data.yawDeg,
					pitchDeg = data.pitchDeg,
					zoomScale = data.zoomScale,
					pan = data.pan,
				})
			end
			local state2 = v2
			if state2 then
				retarget(state2, withOptions(state2.to))
			elseif state then
				state = withOptions(state)
			end
			onChanged()
		end,

		setModel = function(p, flag: boolean)
			instance = p
			if flag then
				refit()
			end
		end,

		focusOn = function(p, data)
			v = p
			startTransition(computeFocusedState(true), data)
		end,

		refit = refit,
		reset = function(data)
			startTransition(computeFocusedState(false), data)
		end,

		rotate = function(a: number, b: number)
			local currentState = state
			local rotationMode = getRotationMode() -- inferred equivalent call
			if not currentState or rotationMode == RotationMode.None then
				return
			end
			cancelTransition() -- inferred equivalent call
			state = clampState({
				target = currentState.target,
				radius = currentState.radius,
				yawDeg = currentState.yawDeg + a,
				pitchDeg =
					if rotationMode == RotationMode.Gimbal then currentState.pitchDeg + b else currentState.pitchDeg,
				zoomScale = currentState.zoomScale,
				pan = currentState.pan,
			})
			onChanged()
		end,

		zoomBySteps = function(p: number)
			local currentState = state
			if not currentState or not interaction.zoom then
				return
			end
			cancelTransition() -- inferred equivalent call
			state = clampState({
				target = currentState.target,
				radius = currentState.radius,
				yawDeg = currentState.yawDeg,
				pitchDeg = currentState.pitchDeg,
				zoomScale = CameraMath.applyZoomSteps(currentState.zoomScale, p),
				pan = currentState.pan,
			})
			onChanged()
		end,

		panByPixels = function(vector: Vector2, vector_2: Vector2)
			local currentState = state
			if not currentState or not interaction.pan or vector_2.X <= 0 or vector_2.Y <= 0 then
				return
			end
			cancelTransition() -- inferred equivalent call
			local studsPerPixel = CameraMath.getStudsPerPixel(
				currentState,
				getFieldOfViewDeg(), -- inferred equivalent call
				vector_2.X / vector_2.Y,
				vector_2.Y
			)

			local product = Vector2.new(-vector.X, vector.Y) * studsPerPixel
			state = clampState({
				target = currentState.target,
				radius = currentState.radius,
				yawDeg = currentState.yawDeg,
				pitchDeg = currentState.pitchDeg,
				zoomScale = currentState.zoomScale,
				pan = currentState.pan + product,
			})
			onChanged()
		end,

		step = function(dt: number)
			local data = v2
			if not data then
				return
			end
			data.elapsed += dt
			local progress = math.min(data.elapsed / data.duration, 1)
			state = getSteppedState(data, progress)
			if progress >= 1 then
				state = data.to
				v2 = nil
			end
			onChanged()
		end,

		isTransitioning = function(): boolean
			return v2 ~= nil
		end,

		getState = function()
			return state
		end,

		getFieldOfViewDeg = getFieldOfViewDeg,
		getCameraCFrame = function(p: number)
			if not state then
				return nil
			end
			return CameraMath.getCameraCFrame(state, getFieldOfViewDeg(), p) -- inferred equivalent call
		end,
	}
end

return createCameraController