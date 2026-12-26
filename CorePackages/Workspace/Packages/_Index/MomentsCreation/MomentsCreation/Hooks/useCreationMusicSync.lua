local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local MomentsTypes = require(parent.MomentsTypes)
local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)

local useAudioPlayback = require(MomentsCreation.Hooks.useAudioPlayback)
local GetFFlagMomentsTTSAudioOverlay = require(MomentsCreation.Flags.GetFFlagMomentsTTSAudioOverlay)
local getTtsDuckScalar = require(MomentsCreation.Audio.getTtsDuckScalar)

local function useCreationMusicSync(p, p2: number, p3)
	local playback = p.playback

	local music, setMusic = React.useState((playback.getMusic(false)))
	local userMuted, setUserMuted = React.useState(playback.getIsMuted(false))
	local state, setState = React.useState(playback.getIsPlaying(false))

	local state2, setState2 = React.useState(
		GetFFlagMomentsTTSAudioOverlay and p3 ~= nil and p3.getState(false) == "playing"
	)

	React.useEffect(function()
		return Signals.createEffect(function(p)
			setMusic(playback.getMusic(p))
			setUserMuted(playback.getIsMuted(p))
			setState(playback.getIsPlaying(p))
			if GetFFlagMomentsTTSAudioOverlay then
				setState2(p3 ~= nil and p3.getState(p) == "playing")
			end
		end)
	end, { playback })

	local isDucking = GetFFlagMomentsTTSAudioOverlay and state2
	local ttsDuckScalar = if isDucking then getTtsDuckScalar() else 1

	local numberRange = React.useMemo(function(): NumberRange?
		if music == nil then
			return nil
		end
		return NumberRange.new(music.startTime, music.startTime + math.max(0, p2))
	end, { music, p2 })

	local audio = useAudioPlayback(music ~= nil, if music ~= nil then music.assetId else nil, {
		autoplay = true,
		looping = true,
		playbackRegion = numberRange or NumberRange.new(0, math.huge),
		duckScalar = ttsDuckScalar,
	})

	React.useEffect(function()
		if music == nil then
			return
		end
		if state then
			audio.playback.play()
		else
			audio.playback.pause()
		end
	end, { music, state })

	React.useEffect(function()
		if music == nil then
			return
		end
		audio.volume.unmute()
	end, { music, userMuted })

	return {
		audio = audio,
		music = music,
		userMuted = userMuted,
		isDucking = isDucking,
	}
end

return useCreationMusicSync