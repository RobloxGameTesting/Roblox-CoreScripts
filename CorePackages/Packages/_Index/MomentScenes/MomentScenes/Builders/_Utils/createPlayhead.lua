local RunService = game:GetService("RunService")

local Types = require(script.Parent.Parent.Parent.Types)

local function defaultClipLength(tracks) -- 1 equivalent call inferred from this helper
	local length = 0
	for _, track in tracks do
		if length < track.Length then
			length = track.Length
		end
	end
	return length
end

local function wrapAction(fn, callback) -- 3 equivalent calls inferred from this helper
	if callback == nil then
		return fn
	end
	return function()
		callback(fn)
	end
end

local function wrapSeek(fn, seek) -- 1 equivalent call inferred from this helper
	if seek == nil then
		return fn
	end
	return function(p: number)
		seek(fn, p)
	end
end

local function wrapBool(fn, getIsPlaying) -- 1 equivalent call inferred from this helper
	if getIsPlaying == nil then
		return fn
	end
	return function()
		return getIsPlaying(fn)
	end
end

local function wrapNumber(fn, getPosition) -- 1 equivalent call inferred from this helper
	if getPosition == nil then
		return fn
	end
	return function()
		return getPosition(fn)
	end
end

local function createPlayhead(data)
	local root = data.root
	local tracks = data.tracks or {}

	local getClipLength = data.getClipLength or function()
		return defaultClipLength(tracks) -- inferred equivalent call
	end

	local getDuration = data.getDuration or getClipLength
	local syncVisuals = data.syncVisuals
	local animator = data.animator
	local canPlay = data.canPlay or function(): boolean
		return getDuration() > 0
	end

	local clamped = 0
	local flag = false
	local flag2 = false
	local heartbeatConnection

	local function stopClock() -- 2 equivalent calls inferred from this helper
		if heartbeatConnection ~= nil then
			heartbeatConnection:Disconnect()
			heartbeatConnection = nil
		end
	end

	local function poseRig() -- 2 equivalent calls inferred from this helper
		if animator ~= nil and not RunService:IsRunning() then
			animator:StepAnimations(0)
		end
	end

	local function applyPlayhead(value: number)
		local duration = getDuration()
		local clipLength = getClipLength()
		if duration <= 0 then
			clamped = 0
			poseRig() -- inferred equivalent call
			if syncVisuals ~= nil then
				syncVisuals(clamped)
			end
			return
		end
		clamped = math.clamp(value, 0, duration)
		if clipLength > 0 then
			for _, track in tracks do
				track.TimePosition = clamped % clipLength
			end
		end
		poseRig() -- inferred equivalent call
		if syncVisuals ~= nil then
			syncVisuals(clamped)
		end
	end

	local function startClock() -- 1 equivalent call inferred from this helper
		if heartbeatConnection ~= nil or flag2 then
			return
		end
		heartbeatConnection = RunService.Heartbeat:Connect(function(dt: number)
			if flag2 or not flag then
				return
			end
			local duration = getDuration()
			if duration <= 0 then
				return
			end
			applyPlayhead((clamped + dt) % duration)
		end)
	end

	applyPlayhead(0)
	return {
		play = wrapAction(function() -- inferred equivalent call
			if flag2 then
				return
			end
			if not canPlay() then
				flag = false
				return
			end
			if syncVisuals ~= nil then
				syncVisuals(clamped)
			end
			for _, track in tracks do
				track:AdjustSpeed(1)
				if not track.IsPlaying then
					track:Play(0)
				end
			end

			applyPlayhead(clamped)
			flag = true
			startClock() -- inferred equivalent call
		end, data.play),
		pause = wrapAction(function() -- inferred equivalent call
			if flag2 then
				return
			end
			stopClock() -- inferred equivalent call
			for _, track in tracks do
				track:AdjustSpeed(0)
			end
			flag = false
		end, data.pause),
		seek = wrapSeek(function(value: number) -- inferred equivalent call
			if flag2 then
				return
			end
			applyPlayhead(value)
		end, data.seek),
		dispose = wrapAction(function() -- inferred equivalent call
			if flag2 then
				return
			end
			flag2 = true
			flag = false
			stopClock() -- inferred equivalent call
			for _, track in tracks do
				track:AdjustSpeed(0)
				track:Stop(0)
			end
			table.clear(tracks)
			root:Destroy()
		end, data.dispose),
		getIsPlaying = wrapBool(function() -- inferred equivalent call
			return flag
		end, data.getIsPlaying),
		getPosition = wrapNumber(function() -- inferred equivalent call
			return clamped
		end, data.getPosition),
		getDuration = getDuration,
	}
end

return createPlayhead