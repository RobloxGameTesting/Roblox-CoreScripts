local PlaybackState = {}

function PlaybackState.new(playing: boolean, reversing: boolean, loading: boolean)
	return {
		Playing = playing,
		Reversing = reversing,
		Loading = loading,
	}
end

return PlaybackState