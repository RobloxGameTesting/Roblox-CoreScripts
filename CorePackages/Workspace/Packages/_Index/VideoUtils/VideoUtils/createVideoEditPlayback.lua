local createVideoEditMusic = require(script.Parent.createVideoEditMusic)
local getVideoEdits = require(script.Parent.getVideoEdits)

local function createVideoEditPlayback(object, p, flag: boolean, callback, p2)
	local v = if p2 then p2.step else game:GetService("RunService").RenderStepped
	local music = if p2 then p2.createMusic else createVideoEditMusic
	local connections = {}
	local result
	local v2 = true
	local loaded = false
	local debounce = false
	local done = false
	local playbackRange = 0
	local timePosition = 0

	local function musicPosition() -- 1 equivalent call inferred from this helper
		return (if p.music then p.music.startTime else 0) + math.max(0, object.TimePosition - playbackRange)
	end

	local function syncMusic() -- 4 equivalent calls inferred from this helper
		if result then
			result.setPosition(musicPosition()) -- inferred equivalent call
		end
	end

	local function updateMusic()
		if not v2 and loaded and object.Playing and not debounce and p.music and result == nil then
			result = music(p.music.assetId, musicPosition)
			syncMusic() -- inferred equivalent call
		end
		if result then
			result.setPlaying(not v2 and loaded and object.Playing and not debounce)
		end
	end

	local function finish() -- 3 equivalent calls inferred from this helper
		if debounce then
			return
		end
		debounce = true
		object:Pause()
		updateMusic()
		local onEnded = callback().onEnded
		if onEnded then
			onEnded()
		end
	end

	local function onLooped() -- 2 equivalent calls inferred from this helper
		syncMusic() -- inferred equivalent call
		updateMusic()
		local onLooped2 = callback().onLooped
		if onLooped2 then
			onLooped2()
		end
	end

	local function onLoaded() -- 1 equivalent call inferred from this helper
		if loaded then
			return
		end
		loaded = true
		playbackRange, timePosition = getVideoEdits.getPlaybackRange(object.TimeLength, p.trim)
		object.TimePosition = playbackRange
		if timePosition <= playbackRange then
			finish() -- inferred equivalent call
		else
			object:Play()
		end
	end

	table.insert(connections, object.Loaded:Connect(onLoaded))
	table.insert(
		connections,
		object.Played:Connect(function()
			if debounce then
				debounce = false
				object.TimePosition = playbackRange
			end
			syncMusic() -- inferred equivalent call
			updateMusic()
		end)
	)

	table.insert(connections, object.Paused:Connect(updateMusic))
	table.insert(
		connections,
		object.Ended:Connect(function()
			if flag and p.trim and timePosition > playbackRange and not debounce then
				object.TimePosition = playbackRange
				onLooped() -- inferred equivalent call
				object:Play()
			else
				finish() -- inferred equivalent call
			end
		end)
	)

	table.insert(connections, object.DidLoop:Connect(onLooped))
	table.insert(
		connections,
		v:Connect(function()
			if loaded and object.Playing and not debounce and p.trim and object.TimePosition >= timePosition then
				if flag then
					object.TimePosition = playbackRange
					onLooped() -- inferred equivalent call
				else
					object.TimePosition = timePosition
					finish() -- inferred equivalent call
				end
			end
		end)
	)

	if object.IsLoaded then
		onLoaded() -- inferred equivalent call
	end

	return {
		setMuted = function(muted: boolean)
			v2 = muted
			if not v2 then
				syncMusic() -- inferred equivalent call
			end
			updateMusic()
		end,
		destroy = function()
			if done then
				return
			end
			done = true
			for _, connection in connections do
				connection:Disconnect()
			end

			object:Pause()
			if result then
				result.destroy()
			end
		end,
	}
end

return createVideoEditPlayback