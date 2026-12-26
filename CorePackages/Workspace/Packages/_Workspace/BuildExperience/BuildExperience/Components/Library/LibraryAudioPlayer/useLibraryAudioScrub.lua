local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local MediaPlayback = require(parent.MediaPlayback)
local React = require(parent.React)

local function useLibraryAudioScrub(data)
	local audioStore = data.audioStore
	local elapsed = data.elapsed
	local duration = data.duration
	local scrub, setScrub = React.useBinding(-1)
	local ref = React.useRef(false)
	ref.current = data.canSeek
	local ref2 = React.useRef(duration)
	ref2.current = duration

	local elapsed2 = React.useMemo(function()
		return React.joinBindings({ elapsed = elapsed, scrub = scrub }):map(function(value)
			return if value.scrub == -1 then value.elapsed else value.scrub * duration
		end)
	end, { elapsed, scrub, duration })
	local progress = React.useMemo(function()
		return React.joinBindings({ elapsed = elapsed, scrub = scrub }):map(function(value)
			if value.scrub ~= -1 then
				return value.scrub
			end
			return if duration > 0 then math.clamp(value.elapsed / duration, 0, 1) else 0
		end)
	end, { elapsed, scrub, duration })

	local onScrubStarted = React.useCallback(function()
		if ref.current then
			setScrub(progress:getValue())
		end
	end, { progress })
	local onScrub = React.useCallback(function(value: number)
		local clamped = math.clamp(value, 0, 1)
		if scrub:getValue() ~= -1 then
			setScrub(clamped)
		elseif ref.current then
			audioStore.seek(clamped * ref2.current)
		end
	end, { audioStore, scrub })
	local onScrubEnded = React.useCallback(function()
		local value = scrub:getValue()
		setScrub(-1)
		if value ~= -1 and ref.current then
			audioStore.seek(value * ref2.current)
		end
	end, { audioStore, scrub })

	React.useEffect(function()
		if not data.canSeek then
			setScrub(-1)
		end
	end, { data.canSeek })

	return {
		elapsed = elapsed2,
		progress = progress,
		onScrubStarted = onScrubStarted,
		onScrub = onScrub,
		onScrubEnded = onScrubEnded,
	}
end

return useLibraryAudioScrub